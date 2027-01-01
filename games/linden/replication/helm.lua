local floor = math.floor
local Helm = {}

-- The complete state of one car for its driver, who calculates on from here. Each number names its scale and takes two
-- bytes, a place in millimetres takes four.
local places = {"x", "y", "z"}
local fields = {
    {"yaw", 32767 / math.pi}, {"vx", 300}, {"vz", 300}, {"turn", 3000}, {"push", 500}, {"pull", 500}, {"spin", 1000},
    {"steer", 20000}, {"speed", 300}, {"slip", 1000}, {"gear", 1}, {"shift", 5000}, {"rpm", 1}, {"boost", 30000},
    {"nitro", 30000}, {"rise", 500}, {"hover", 30000}, {"pitch", 32767 / math.pi}, {"roll", 32767 / math.pi},
    {"wx", 1000}, {"wz", 1000},
}
local flags = {"burning", "unleashed", "vx", "tumbling"}
local size = 4 + 4 * #places + 2 * #fields

local function word(n)
    return string.char(floor(n / 256) % 256, n % 256)
end

-- Something that is not a number goes out as zero.
local function scaled(value, scale)
    if value ~= value then value = 0 end
    return word(math.max(0, math.min(65535, floor((value or 0) * scale + 0.5) + 32768)))
end

-- Nothing for a car without a real place. Its driver then goes on with the forecast.
function Helm.write(car, tick)
    for _, key in ipairs(places) do if car[key] - car[key] ~= 0 then return end end
    local mask = 0
    for i, key in ipairs(flags) do if car[key] then mask = mask + 2^(i-1) end end
    local rows = {word(car.id) .. string.char(car.clock, mask)}
    for _, key in ipairs(places) do
        local mm = floor(car[key] * 1000 + 0.5)
        rows[#rows+1] = word(floor(mm / 65536) + 32768) .. word(mm % 65536)
    end
    for _, field in ipairs(fields) do rows[#rows+1] = scaled(car[field[1]], field[2]) end
    return "obj O" .. tick .. "\n" .. table.concat(rows)
end

local function number(data, i)
    local high, low = data:byte(i, i + 1)
    return high * 256 + low
end

-- Return the tick and the state. A car without a velocity over the ground is a cycle.
function Helm.read(data)
    local tick, start = data:match("^obj O(%d+)\n()")
    if not tick or #tick > 12 or #data ~= start - 1 + size then return end
    local state, mask = {id = number(data, start), clock = data:byte(start + 2)}, data:byte(start + 3)
    local i = start + 4
    for _, key in ipairs(places) do
        state[key] = ((number(data, i) - 32768) * 65536 + number(data, i + 2)) / 1000
        i = i + 4
    end
    for _, field in ipairs(fields) do
        state[field[1]] = (number(data, i) - 32768) / field[2]
        i = i + 2
    end
    state.burning, state.unleashed = mask % 2 >= 1, mask % 4 >= 2
    state.tumbling = mask % 16 >= 8 or nil
    if mask % 8 < 4 then state.vx, state.vz, state.turn = nil, nil, nil end
    if state.shift == 0 then state.shift = nil end
    return tonumber(tick), state
end

return Helm
