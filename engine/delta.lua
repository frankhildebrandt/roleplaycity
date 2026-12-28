local Delta = {}
local floor, char = math.floor, string.char

function Delta.quantize(v)
    return floor(v * 1000 + 0.5)
end

-- Common case: same roster, same doors. The absolute tick fits in 40 bits and its base is a recent tick.
function Delta.motion(tick, lag, tail)
    local prefix = "M" .. char(tick % 256, floor(tick / 256) % 256, floor(tick / 65536) % 256,
                               floor(tick / 16777216) % 256, floor(tick / 4294967296), lag)
    return prefix .. (tail == "" and "\0" or tail:sub(2))
end

function Delta.tick(data)
    local a, b, c, d, e = data:byte(2, 6)
    if e then return a + 256 * (b + 256 * (c + 256 * (d + 256 * e))) end
end

local function signed(n, modulus)
    return n >= modulus / 2 and n - modulus or n
end

local function u16(bytes, index)
    return bytes:byte(index) + 256 * bytes:byte(index + 1)
end

-- Check the fixed fields as a unit before reading the variable-length replacement.
local function unpack(bytes, i, flags, p)
    local pos, turn = flags % 4, floor(flags / 4) % 4
    local speed = (flags % 32 >= 16 and 2 or 0) + floor(flags / 64)
    if flags == 0 or flags > 127 or pos == 3 or turn == 3 or speed == 3 then return end
    local size = (pos > 0 and pos + 2 or 0) + turn + speed
    if i + size > #bytes + 1 then return end
    local x, z = Delta.quantize(p.x), Delta.quantize(p.z)
    if pos == 1 then
        local a, b, c = bytes:byte(i, i + 2)
        x, z = x + signed(a + b % 16 * 256, 4096), z + signed(floor(b / 16) + c * 16, 4096)
        i = i + 3
    elseif pos == 2 then
        x, z = x + signed(u16(bytes, i), 65536), z + signed(u16(bytes, i + 2), 65536)
        i = i + 4
    end
    local yaw, velocity = Delta.quantize(p.yaw), Delta.quantize(p.speed)
    if turn == 1 then yaw = yaw + signed(bytes:byte(i), 256)
    elseif turn == 2 then yaw = signed(u16(bytes, i), 65536) end
    i = i + turn
    if speed == 1 then velocity = bytes:byte(i) * 50
    elseif speed == 2 then velocity = u16(bytes, i) end
    i = i + speed
    local extra = p.extra
    if flags % 64 >= 32 then
        local left, right, span = bytes:byte(i, i + 2)
        if not span or left + right > #extra or i + 2 + span > #bytes then return end
        extra = extra:sub(1, left) .. bytes:sub(i + 3, i + 2 + span) .. extra:sub(#extra - right + 1)
        i = i + 3 + span
    end
    return i, x, z, yaw, velocity, extra
end

function Delta.read(bytes, i, base)
    local slot = bytes:byte(i)
    if not slot then return end
    local id = slot % 128 + 1
    local p, flags = base.players[id], 1
    if slot >= 128 then i, flags = i + 1, bytes:byte(i + 1) end
    if not p or not flags then return end
    return id, unpack(bytes, i + 1, flags, p)
end

return Delta
