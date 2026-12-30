local Weather = require("games.linden.environment.weather")
-- A cell is a shower, a thunderstorm or a fog bank on its way. Its numbers never change, and its place and strength
-- follow from the shared clock. The server and all clients therefore compute the same weather for a place.
local Cells = {kinds = {"rain", "storm", "fog"}, fade = 90, drying = 240}

-- The outer and inner reach of cloud, rain, fog and thunder as shares of the radius. Clouds announce a shower.
local reach = {{1.6, 0.9}, {1, 0.6}, {1.2, 0.4}, [5] = {0.8, 0.4}}
local max, min, sqrt = math.max, math.min, math.sqrt

local function ease(t)
    t = max(0, min(1, t))
    return t * t * (3 - 2 * t)
end

Cells.ease = ease

local function within(cell, distance, range)
    return ease((range[1] - distance / cell.radius) / (range[1] - range[2]))
end

-- A cell gathers after its birth and fades towards its end.
function Cells.strength(cell, seconds)
    return cell.power * ease((seconds - cell.born) / Cells.fade) * ease((cell.stop - seconds) / Cells.fade)
end

function Cells.place(cell, seconds)
    local age = seconds - cell.born
    return cell.x + cell.vx * age, cell.z + cell.vz * age
end

-- The ground gets wet with the rain and dries once its core has passed, so a wet trail stays behind a moving shower.
local function moisture(cell, dx, dz, distance, rained, idle)
    local speed = sqrt(cell.vx^2 + cell.vz^2)
    local ahead = (dx * cell.vx + dz * cell.vz) / speed
    local aside2 = max(0, distance^2 - ahead^2)
    local chord2 = max(0, (reach[2][2] * cell.radius)^2 - aside2)
    local lag = max(0, -ahead - sqrt(chord2)) / speed
    local grown = ease((rained - lag - cell.born) / Cells.fade)
    local nearest = lag > 0 and sqrt(aside2 + chord2) or distance
    return cell.power * grown * max(0, 1 - (lag + idle) / Cells.drying) * within(cell, nearest, reach[2])
end

-- Raise the values of a place to those of the cell above it.
local function add(weather, cell, x, z, seconds)
    local rained = min(seconds, cell.stop)
    if rained <= cell.born then return end
    local cx, cz = Cells.place(cell, rained)
    local dx, dz = x - cx, z - cz
    local distance, strength = sqrt(dx * dx + dz * dz), Cells.strength(cell, seconds)
    local kind = Weather.types[Cells.kinds[cell.kind]]
    for i, range in pairs(reach) do
        weather[i] = max(weather[i], kind[i] * strength * within(cell, distance, range))
    end
    weather[4] = max(weather[4], kind[4] * moisture(cell, dx, dz, distance, rained, seconds - rained))
end

-- The weather at a place. A climate without cells has the same weather everywhere.
function Cells.at(climate, x, z)
    if not climate.cells or #climate.cells == 0 then return climate.weather end
    local weather = {unpack(climate.base)}
    for _, cell in ipairs(climate.cells) do add(weather, cell, x, z, climate.seconds) end
    return weather
end

local fields = {"kind", "born", "stop", "x", "z", "vx", "vz", "radius", "power"}
local form = "%d %.1f %.1f %.0f %.0f %.2f %.2f %.0f %.4f"
Cells.most = 16

function Cells.encode(cell)
    return form:format(cell.kind, cell.born, cell.stop, cell.x, cell.z, cell.vx, cell.vz, cell.radius, cell.power)
end

local function sound(cell)
    return Cells.kinds[cell.kind] and cell.stop > cell.born and cell.radius > 0 and cell.vx^2 + cell.vz^2 > 0
        and cell.power >= 0 and cell.power <= 1
end

-- Read all cells from this number on, nothing if one of them makes no sense.
function Cells.list(numbers, first)
    local count = (#numbers - first + 1) / #fields
    if count % 1 ~= 0 or count > Cells.most then return end
    local cells = {}
    for n = 1, count do
        local cell = {}
        for i, name in ipairs(fields) do cell[name] = numbers[first + (n - 1) * #fields + i - 1] end
        if not sound(cell) then return end
        cells[n] = cell
    end
    return cells
end

return Cells
