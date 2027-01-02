local symbols = require("games.linden.symbols")
local floor = math.floor
local Condition = {new = 1000 * 2^30, width = 8, soil = 2^40}

-- Reserve both endpoints for exactly full/empty or intact/disabled. Something that is not a number counts as empty.
function Condition.quantize(value)
    if not (value > 0) then return 0 end
    if value >= 1 then return 1000 end
    return math.max(1, math.min(999, floor(value * 1000 + 0.5)))
end

local function whole(value, most)
    return value > 0 and math.min(most, floor(value + 0.5)) or 0
end

-- Six bits of dirt, two 10-bit gauges and five 4-bit impact zones fit in eight alphabet characters.
function Condition.sample(car)
    return whole((car.dirt or 0) * 63, 63) * Condition.soil
        + (Condition.quantize(car.energy or 1) * 1024 + Condition.quantize(car.damage or 0)) * 2^20 + whole(car.dents or 0, 2^20 - 1)
end

function Condition.write(value)
    local digits = {}
    for i = Condition.width, 1, -1 do
        digits[i], value = symbols[value % 64], floor(value / 64)
    end
    return table.concat(digits)
end

function Condition.read(data, start)
    local value = 0
    for i = start, start + Condition.width - 1 do
        local n = symbols.index[data:byte(i)]
        if not n then return end
        value = value * 64 + n
    end
    if floor(value / 2^20) % 1024 > 1000 or floor(value / 2^30) % 1024 > 1000 then return end
    return value
end

function Condition.apply(car, value)
    car.dirt, car.energy = floor(value / Condition.soil) / 63, floor(value / 2^30) % 1024 / 1000
    car.damage, car.dents = floor(value / 2^20) % 1024 / 1000, value % 2^20
end

return Condition
