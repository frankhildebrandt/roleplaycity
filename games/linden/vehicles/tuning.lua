local symbols = require("games.linden.symbols")
local models = require("games.linden.vehicles.catalog")
local profiles = require("games.linden.vehicles.power.profiles")
local Parts = require("games.linden.vehicles.tuning.parts")
local Setting = require("games.linden.vehicles.tuning.setting")
local Tuning = {stock = "000000"}
local floor, max = math.floor, math.max

-- The digit order is shared by saved garages and the reliable fleet updates. The first block is as old as the workshop.
-- The second one follows only when a part in it differs from the factory. Its radices leave room for more choices, and
-- six bits at its end are still free. The fine tuning comes last and brings the second block along.
local first = {
    {"paint", 129, 3500}, {"accent", 129, 1500}, {"trim", 129, 1500}, {"rim", 20, 11000}, {"wrap", 16, 7500},
    {"service", 4, 0}, {"motor", 3}, {"brakes", 3},
}
local second = {
    {"chip", 8}, {"charger", 8}, {"exhaust", 8}, {"gearbox", 8}, {"gearing", 8}, {"nitro", 8}, {"tyres", 8},
    {"strut", 8}, {"spoiler", 16}, {"kit", 8}, {"glow", 256}, {"pulse", 8},
}
local base, extra = 6, 8
local none = ("0"):rep(extra)
local parts = base + extra
Tuning.width = parts + Setting.width

local kinds = {}
for kind, spec in ipairs(models) do kinds[spec] = kind end

local function write(fields, fit, width)
    local n = 0
    for i = #fields, 1, -1 do n = n * fields[i][2] + (fit[fields[i][1]] or 0) end
    local digits = {}
    for i = 1, width do digits[i], n = symbols[n % 64], floor(n / 64) end
    return table.concat(digits)
end

local function read(fields, code, start, width, fit)
    local n = 0
    for i = start + width - 1, start, -1 do
        local digit = symbols.index[code:byte(i)]
        if not digit then return false end
        n = n * 64 + digit
    end
    for _, field in ipairs(fields) do fit[field[1]], n = n % field[2], floor(n / field[2]) end
    return n == 0
end

-- Tell whether a model takes a part. Cycles only wear paint, electric cars have nothing to burn, and lorries, buses
-- and ambulances carry neither wings nor skirts.
function Tuning.takes(spec, key)
    local kind = kinds[spec]
    if spec.cycle then return key == "paint" or key == "accent" end
    if Parts.combustion[key] then return profiles[kind].idle > 0 end
    if key == "spoiler" or key == "kit" then return kind ~= 8 and kind ~= 9 and kind ~= 17 end
    return true
end

local function valid(spec, fit)
    for key, value in pairs(fit) do
        if Setting.field(key) and not Setting.valid(key, value) then return false end
        if value ~= 0 and (not Tuning.takes(spec, key) or Parts[key] and not Parts[key][value + 1]) then return false end
    end
    return true
end

function Tuning.encode(fit)
    return Tuning.trim(write(first, fit, base) .. write(second, fit, extra) .. Setting.write(fit))
end

function Tuning.decode(spec, code)
    if not spec or type(code) ~= "string" or #code ~= base and #code ~= parts and #code ~= Tuning.width then return end
    if #code > base and Tuning.trim(code) ~= code then return end
    local fit = {}
    if #code == base then for _, field in ipairs(second) do fit[field[1]] = 0 end
    elseif not read(second, code, base + 1, extra, fit) then return end
    if #code < Tuning.width then Setting.reset(fit)
    elseif not Setting.read(code, parts + 1, fit) then return end
    if read(first, code, 1, base, fit) and valid(spec, fit) then return fit end
end

-- A fixed width for rows on the wire.
function Tuning.pad(code)
    return code .. ("0"):rep(Tuning.width - #code)
end

function Tuning.trim(code)
    if code:sub(parts + 1) == Setting.none then code = code:sub(1, parts) end
    return code:sub(base + 1) == none and code:sub(1, base) or code
end

-- Factory resets and public-service trials are free. The workshop takes the old part in exchange and charges the
-- difference. Paint, rims and wraps cost the same each time.
function Tuning.price(before, after)
    local total = 0
    for _, fields in ipairs({first, second}) do
        for _, field in ipairs(fields) do
            local key, price = field[1], field[3]
            local old, new = before[key], after[key]
            if price and new > 0 and new ~= old then total = total + price
            elseif Parts[key] and new ~= old then
                total = total + max(0, (Parts[key][new + 1].price or 0) - (Parts[key][old + 1].price or 0))
            end
        end
    end
    return total
end

-- The shape is what can be seen of it. The renderer keeps its meshes while only the fine tuning changes.
function Tuning.apply(car, code)
    car.code, car.fit = code, Tuning.decode(car.spec, code)
    car.shape = Tuning.trim(code:sub(1, parts))
    car.drop = Parts.sum(car.fit).drop
end

-- Empty garages have no suffix, and the second block has its own, so profiles from before still round-trip byte for
-- byte.
function Tuning.save(garage)
    local rows, tails = {}, {}
    for kind, code in pairs(garage or {}) do
        if not Tuning.decode(models[kind], code) or code == Tuning.stock then return end
        local head, tail = code:sub(1, base), code:sub(base + 1)
        if head ~= Tuning.stock then rows[#rows + 1] = symbols[kind] .. head end
        if tail ~= "" then tails[#tails + 1] = symbols[kind] .. tail end
    end
    table.sort(rows)
    table.sort(tails)
    return (#rows == 0 and "" or ":G" .. table.concat(rows)) .. (#tails == 0 and "" or ":T" .. table.concat(tails))
end

function Tuning.read(rows, tails)
    if not rows and not tails then return end
    local garage = {}
    for i = 1, #(rows or ""), base + 1 do
        local kind = symbols.index[rows:byte(i)]
        if not kind then return end
        garage[kind] = rows:sub(i + 1, i + base)
    end
    for i = 1, #(tails or ""), extra + 1 do
        local kind = symbols.index[tails:byte(i)]
        if not kind then return end
        garage[kind] = (garage[kind] or Tuning.stock) .. tails:sub(i + 1, i + extra)
    end
    return garage
end

return Tuning
