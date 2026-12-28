local symbols = require("games.linden.symbols")
local models = require("games.linden.vehicles.catalog")
local Tuning = {stock = "000000"}

-- The digit order is shared by saved garages and the reliable fleet updates.
local fields = {
    {"paint", 129, 3500}, {"accent", 129, 1500}, {"trim", 129, 1500},
    {"rim", 20, 11000}, {"wrap", 16, 7500}, {"service", 4, 0},
    {"motor", 3, 25000}, {"brakes", 3, 16000},
}

function Tuning.encode(fit)
    local n = 0
    for i = #fields, 1, -1 do
        local field = fields[i]
        n = n * field[2] + fit[field[1]]
    end
    local digits = {}
    for i = 1, 6 do
        digits[i] = symbols[n % 64]
        n = math.floor(n / 64)
    end
    return table.concat(digits)
end

function Tuning.decode(spec, code)
    if not spec or type(code) ~= "string" or #code ~= 6 then return end
    local n, fit = 0, {}
    for i = 6, 1, -1 do
        local digit = symbols.index[code:byte(i)]
        if not digit then return end
        n = n * 64 + digit
    end
    for i, field in ipairs(fields) do
        local value = n % field[2]
        if spec.cycle and i > 2 and value ~= 0 then return end
        fit[field[1]] = value
        n = math.floor(n / field[2])
    end
    if n == 0 then return fit end
end

-- Factory resets and public-service trials are free. Only charge the difference for upgrades.
function Tuning.price(before, after)
    local total = 0
    for _, field in ipairs(fields) do
        local key = field[1]
        if after[key] > 0 and after[key] ~= before[key] then
            local tiers = key == "motor" or key == "brakes"
            total = total + field[3] * (tiers and math.max(0, after[key] - before[key]) or 1)
        end
    end
    return total
end

function Tuning.apply(car, code)
    car.code, car.fit = code, Tuning.decode(car.spec, code)
end

-- Empty garages have no suffix, so pre-workshop profiles still round-trip byte for byte.
function Tuning.save(garage)
    local rows = {}
    for kind, code in pairs(garage or {}) do
        if not Tuning.decode(models[kind], code) or code == Tuning.stock then return end
        rows[#rows + 1] = symbols[kind] .. code
    end
    table.sort(rows)
    return #rows == 0 and "" or ":G" .. table.concat(rows)
end

function Tuning.read(rows)
    local garage = {}
    for i = 1, #rows, 7 do
        local kind = symbols.index[rows:byte(i)]
        if not kind then return end
        garage[kind] = rows:sub(i+1, i+6)
    end
    return garage
end

return Tuning
