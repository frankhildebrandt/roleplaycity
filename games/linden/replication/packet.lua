local profiles = require("games.linden.vehicles.power.profiles")
local Packet = {}
local Fleet = require("games.linden.admin.fleet")
local floor, abs, char = math.floor, math.abs, string.char
local angle = 32767 / math.pi
local pace, burning = 300, 32768     -- up to 109 m/s in either direction. The top bit of the gear marks nitrous oxide.
local width, limit = 24, 1024
local ground = 2^20     -- millimetres below zero that fit into a car's elevation
-- A dead engine writes the kind of a car in lower case. The top bit marks a locked one.
local silent, shut = 32, 128
local perPacket = floor((limit - #"obj 999999999999 U99\n") / width)

-- Use network byte order without relying on string.pack, which LuaJIT lacks.
local function word(n)
    return char(floor(n / 256), n % 256)
end

local function position(value)
    local mm = floor(value * 1000 + 0.5)
    return word(floor(mm / 65536) + 32768) .. word(mm % 65536)
end

local function scaled(value, scale)
    return word(floor(value * scale + 0.5) + 32768)
end

-- Choose the same encoding for q and -q, including half turns with a zero scalar.
local function orientation(p)
    local sign = p.qw ~= 0 and p.qw or p.qy ~= 0 and p.qy or p.qx ~= 0 and p.qx or p.qz
    local scale = sign < 0 and -32767 or 32767
    return scaled(p.qx, scale) .. scaled(p.qy, scale) .. scaled(p.qz, scale) .. scaled(p.qw, scale)
end

-- Each row carries an absolute pose, including ownership, even on the lossy channel. A car that rolls over does not
-- steer and sends its tilt instead.
function Packet.row(p)
    if p.yaw then
        -- A car ID fits in a byte, elevation in 21 bits. Three bits above it hold the brake lamps and the indicators.
        local engine = (p.burning and burning or 0) + (1 + (p.gear or 0)) * 4096 + floor((p.rpm or 0) / 5 + 0.5)
        local lamps = (p.braking and 1 or 0) + 2 * (p.signal or 0)
        local y = floor(p.y * 1000 + 0.5) + ground + lamps * 2 * ground
        local kind, a, b = "C", scaled(p.steer, 10000), scaled(p.wheel, angle)
        if p.tumbling then kind, a, b = "T", scaled(p.pitch, angle), scaled(p.roll, angle) end
        kind = char(kind:byte() + (p.off and silent or 0) + (p.locked and shut or 0))
        return kind .. char(floor(engine/256), p.id, p.driver or 0) .. position(p.x)
            .. char(floor(y/65536)) .. word(y % 65536) .. char(engine % 256) .. position(p.z)
            .. scaled(p.yaw, angle) .. scaled(p.speed, pace)
            .. a .. b
    end
    return (p.asleep and "S" or "A") .. word(p.id) .. char(p.held or 0)
        .. position(p.x) .. position(p.y) .. position(p.z) .. orientation(p)
end

-- Every part stands alone. The count also catches truncation at a row boundary.
function Packet.batch(tick, rows, initial)
    local packets = {}
    for first = 1, #rows, perPacket do
        local last = math.min(first + perPacket - 1, #rows)
        local header = ("obj %d %s%d\n"):format(tick, initial and "I" or "U", last - first + 1)
        packets[#packets + 1] = header .. table.concat(rows, "", first, last)
    end
    return packets
end

local function number(data, i)
    local hi, lo = data:byte(i, i + 1)
    return hi * 256 + lo
end

local function metres(data, i)
    return ((number(data, i) - 32768) * 65536 + number(data, i + 2)) / 1000
end

function Packet.remove(id)
    return "D" .. word(id) .. string.rep("\0", width-3)
end

-- Split the first byte of a car into its kind, the ignition and the lock.
local function state(code)
    local locked = code >= shut
    code = code % shut
    local off = code >= silent + 65
    return char(off and code - silent or code), off, locked
end

local function read(data, i, receiver)
    local kind, off, locked = state(data:byte(i))
    local id, owner = number(data, i + 1), data:byte(i + 3)
    if kind == "D" then
        if Fleet.extra(id) and data:sub(i, i+width-1) == Packet.remove(id) then
            return id, {removed = true}
        end
        return
    end
    if owner > 128 or (kind ~= "C" and kind ~= "T" and kind ~= "A" and kind ~= "S") then return end
    local vehicle = kind == "C" or kind == "T"
    if not vehicle and (off or locked) then return end
    if vehicle then id = data:byte(i + 2) end
    local object = (vehicle and receiver.cars or receiver.bodies)[id]
    if vehicle and Fleet.extra(id) then object = id end
    if not object then return end
    local x, z = metres(data, i + 4), metres(data, i + 12)
    local y = vehicle and (data:byte(i+8) % 32 * 65536 + number(data, i+9) - ground) / 1000 or metres(data, i+8)
    if abs(x) > receiver.edge or abs(z) > receiver.edge or abs(y) > 1024 then return end
    local a, b = number(data, i + 16) - 32768, number(data, i + 18) - 32768
    local c, d = number(data, i + 20) - 32768, number(data, i + 22) - 32768
    if owner == 0 then owner = nil end
    if vehicle then
        local tumbling = kind == "T"
        local speed, steer = b / pace, tumbling and 0 or c / 10000
        if abs(a) > 32767 or abs(d) > 32767 or abs(speed) > 105 or abs(steer) > 0.62 then return end
        local engine = data:byte(i+1) * 256 + data:byte(i+11)
        local boosted = engine >= burning
        engine = engine % burning
        local gear, rpm = floor(engine / 4096) - 1, (engine % 4096) * 5
        local model = Fleet.extra(id) and Fleet.kind(id) or object.kind
        local spec = profiles[model or 1]
        if gear > spec.gears or rpm > spec.redline + 2.5 then return end
        local lamps = floor(data:byte(i+8) / 32)
        return object, {x = x, y = y, z = z, driver = owner, gear = gear, rpm = rpm,
            braking = lamps % 2 == 1, signal = floor(lamps / 2), off = off, locked = locked,
            burning = boosted, yaw = a / angle, speed = speed, steer = steer, wheel = not tumbling and d / angle or nil,
            tumbling = tumbling or nil, pitch = tumbling and c / angle or nil, roll = tumbling and d / angle or nil}
    end
    local norm = math.sqrt(a*a + b*b + c*c + d*d)
    if abs(norm - 32767) > 1 or math.min(a, b, c, d) < -32767 then return end
    return object, {x = x, y = y, z = z, held = owner, asleep = kind == "S",
        qx = a / norm, qy = b / norm, qz = c / norm, qw = d / norm}
end

-- Validate the entire packet before publishing even the first row.
function Packet.decode(data, receiver)
    if type(data) ~= "string" or #data > limit then return end
    local tick, mode, count, start = data:match("^obj (%d+) ([IU])(%d+)\n()")
    if not tick or #tick > 12 or #count > 2 then return end
    count = tonumber(count)
    if count < 1 or count > perPacket or #data ~= start - 1 + width * count then return end
    local changes = {}
    for i = start, #data, width do
        local object, pose = read(data, i, receiver)
        if not object or changes[object] then return end
        pose.row = data:sub(i, i + width - 1)
        changes[object] = pose
    end
    return tonumber(tick), changes, mode == "I"
end

return Packet
