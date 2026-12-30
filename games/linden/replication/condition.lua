local symbols = require("games.linden.symbols")
local floor = math.floor
local Condition = {new = 1000 * 1024 * 65536, width = 7, soil = 2^36}

-- Reserve both endpoints for exactly full/empty or intact/disabled.
function Condition.quantize(value)
    if value <= 0 then return 0 end
    if value >= 1 then return 1000 end
    return math.max(1, math.min(999, floor(value * 1000 + 0.5)))
end

-- Six bits of dirt, two 10-bit gauges and four 4-bit impact zones fit in seven alphabet characters.
function Condition.sample(car)
    return floor((car.dirt or 0) * 63 + 0.5) * Condition.soil
        + (Condition.quantize(car.energy or 1) * 1024 + Condition.quantize(car.damage or 0)) * 65536 + (car.dents or 0)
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
    if floor(value / 65536) % 1024 > 1000 or floor(value / 67108864) % 1024 > 1000 then return end
    return value
end

function Condition.apply(car, value)
    car.dirt, car.energy = floor(value / Condition.soil) / 63, floor(value / 67108864) % 1024 / 1000
    car.damage, car.dents = floor(value / 65536) % 1024 / 1000, value % 65536
end

return Condition
