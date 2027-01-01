local Delta = require("engine.delta")
local Views = require("engine.views")
local Protocol = {events = 0, movement = 1, voice = 2, version = 48, interval = 2, radio = "radio", phone = "phone"}

-- Reserve room for later features of a figure, in its replicated state and in the request that creates it.
Protocol.stateLimit, Protocol.requestLimit, Protocol.serviceLimit = 1024, 1024, 8196

-- Each talk spurt starts at zero, then advances from 1 to 255 independently of the call tag.
function Protocol.audio(packet, line, sequence)
    local prefix = line == Protocol.radio and "\2" or line and "\0" .. line .. " " or "\1"
    return prefix .. string.char(sequence or 0) .. packet
end

function Protocol.readAudio(data)
    local line, start = nil, 2
    if data:byte(1) == 0 then
        line, start = data:match("^%z(%d+) ()")
        if not line or #line > 12 then return end
    elseif data:byte(1) == 2 then
        line = Protocol.radio
    elseif data:byte(1) ~= 1 then
        return
    end
    if start < #data then return data:sub(start + 1), line, data:byte(start) end
end

-- Towards the listeners a radio frame names its speaker, who may be far outside their view.
function Protocol.relay(id, packet, sequence)
    return string.char(255, id, sequence or 0) .. packet
end

-- A phone on loudspeaker plays the far end of a call to the people around its carrier.
function Protocol.aloud(id, gain, packet, sequence)
    return string.char(254, id, gain, sequence or 0) .. packet
end

function Protocol.validName(name)
    return name and #name <= 16 and name:match("^[%w_%-]+$") ~= nil
end

function Protocol.join(game, name)
    assert(Protocol.validName(name), "Name must be 1-16 letters (A-Z), digits, underscores or hyphens")
    return ("join %d %s %s"):format(Protocol.version, game.id, name)
end

function Protocol.readJoin(game, data)
    local version, package, name = data:match("^join (%d+) ([%w_]+) ([%w_%-]+)$")
    if tonumber(version) == Protocol.version and package == game.id and Protocol.validName(name) then
        return name
    end
end

local round = Delta.quantize

-- Two signed axes at the original 1/1000 precision and the two modifier keys fit in 24 bits.
function Protocol.move(x, z, run, control)
    local a, b = round(x) + 1000, round(z) + 1000
    local flags = (run and 64 or 0) + (control and 128 or 0)
    return string.char(a % 256, math.floor(a / 256) + b % 32 * 8, math.floor(b / 32) + flags)
end

-- Two bytes identify the acknowledged tick within the short per-peer history, including at wraparound.
function Protocol.receipt(tick)
    return string.char(tick % 256, math.floor(tick / 256) % 256)
end

-- A driver's input carries one more byte, the number of the forecast tick it belongs to.
function Protocol.readMove(data)
    local size = #data
    local ack
    if size == 2 or size == 5 or size == 6 then ack = data:byte(-2) + 256 * data:byte(-1) end
    if size < 3 or size > 6 then return nil, ack end
    local stamp
    if size == 4 or size == 6 then stamp = data:byte(4) end
    local a, b, c = data:byte(1, 3)
    local x, z = a + b % 8 * 256 - 1000, math.floor(b / 8) + (c % 64) * 32 - 1000
    if x > 1000 or z > 1000 then return end
    local scale = math.max(1000, math.sqrt(x * x + z * z))
    return {x = x / scale, z = z / scale, run = c % 128 >= 64, control = c >= 128}, ack, stamp
end

local function playerRow(p, game)
    local extra = game.state and game.state.encode(p.state) or "-"
    assert(#extra <= Protocol.stateLimit and extra:match("^[%w_:~%-]+$"), "Invalid game state")
    return extra, round(p.x), round(p.z), round(p.yaw), round(p.speed)
end

function Protocol.rows(sim)
    return Views.rows(sim, playerRow)
end

function Protocol.snapshot(sim, player, rows, base)
    return Views.packet(sim, player, rows or Protocol.rows(sim), base)
end

local function decode(game, id, name, x, z, yaw, speed, extra, old)
    local edge = game.layout.size * (game.layout.extent + 0.5)
    if id < 1 or id > game.capacity or not Protocol.validName(name) then return end
    if math.max(math.abs(x), math.abs(z)) >= edge * 1000 or math.abs(yaw) > 3150 or speed > 100000 then return end
    local state
    if old and old.extra == extra then
        state = old.state
    elseif #extra > Protocol.stateLimit or not extra:match("^[%w_:~%-]+$") then
        return
    elseif game.state then
        state = game.state.decode(extra)
        if not state then return end
    elseif extra ~= "-" then
        return
    end
    return {id = id, name = name, x = x / 1000, z = z / 1000, yaw = yaw / 1000,
            speed = speed / 1000, extra = extra, state = state}
end

local function readFull(line, game)
    local id, name, x, z, yaw, speed, extra =
        line:match("^P (%d+) ([%w_%-]+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+) ([%w_:~%-]+)$")
    if id then return decode(game, tonumber(id), name, tonumber(x), tonumber(z), tonumber(yaw), tonumber(speed), extra) end
end

-- New identities, departures and doors stay readable. A counted binary tail contains only changes.
local function changes(data, start, game, base, players, changed)
    local count = data:byte(start + 1)
    if not base or not count or count < 1 or count > game.capacity then return end
    local index = start + 2
    for _ = 1, count do
        local id, nextIndex, x, z, yaw, speed, extra = Delta.read(data, index, base)
        if not nextIndex or changed[id] then return end
        local p = base.players[id]
        players[id] = decode(game, id, p.name, x, z, yaw, speed, extra, p)
        if not players[id] then return end
        changed[id], index = true, nextIndex
    end
    if index == #data + 1 then return count end
end

-- With no changes to membership or doors, only previously known slots can occur.
local function motion(data, game, history)
    local tick = Delta.tick(data)
    local lag, count = data:byte(7, 8)
    if not count or lag == 0 then return end
    local base = history and history[tick - lag]
    if not base then return end
    local players = {}
    if count == 0 then
        if #data ~= 8 then return end
    elseif not changes(data, 7, game, base, players, {}) then
        return
    end
    for id, p in pairs(base.players) do players[id] = players[id] or p end
    return {tick = tick, count = base.count, players = players, open = base.open}
end

-- Rebuild a fresh view so a lost delta cannot mutate the displayed or acknowledged state.
function Protocol.readSnapshot(data, game, history)
    if data:sub(1, 1) == "M" then return motion(data, game, history) end
    local tick, count, ref = data:match("^[SB] (%d+) (%d+) (%d+)\n")
    if not tick then tick, count = data:match("^S (%d+) (%d+)\n") end
    if not tick or #tick > 12 then return end
    tick, count = tonumber(tick), tonumber(count)
    if count < 1 or count > game.capacity then return end
    local base = ref and history and history[tonumber(ref)]
    if ref and (not base or base.tick >= tick) then return end
    local players, open, changed = {}, {}, {}
    local visible = 0
    local tail = data:find("\0", 1, true)
    if (tail ~= nil) ~= (data:sub(1, 1) == "B") then return end
    if tail then
        visible = changes(data, tail, game, base, players, changed)
        if not visible then return end
        data = data:sub(1, tail - 1)
    end
    for line in data:gmatch("\n([^\n]+)") do
        if #line > 54 + Protocol.stateLimit then return end
        local door = line:match("^D (%d+)$")
        local removed = tonumber(line:match("^R (%d+)$"))
        if door then
            open[tonumber(door)] = true
        elseif removed then
            if not base or not base.players[removed] or changed[removed] then return end
            changed[removed] = true
        else
            local p = readFull(line, game)
            if not p or changed[p.id] then return end
            players[p.id], changed[p.id], visible = p, true, visible + 1
        end
    end
    if base then
        for id, p in pairs(base.players) do
            if not changed[id] then players[id], visible = p, visible + 1 end
        end
    end
    if visible == 0 or visible > count then return end
    return {tick = tick, count = count, players = players, open = open}
end

return Protocol
