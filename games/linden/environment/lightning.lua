local Cells = require("games.linden.environment.cells")
-- Lightning follows from the shared clock and the shared weather, so everybody sees the same flash at the same place.
-- One strike falls in every interval, however many thunderstorms there are.
local Lightning = {interval = 6, spread = 4200, sound = 340}

local function chance(index, salt)
    return (math.sin(index * 12.9898 + salt * 78.233) * 43758.5453) % 1
end

local function nearest(place, viewer)
    return place + Lightning.spread * math.floor((viewer - place) / Lightning.spread + 0.5)
end

-- The thunderstorms on their way at this time and their strengths.
local function storms(climate, time)
    local list = {}
    for _, cell in ipairs(climate.cells or {}) do
        local strength = Cells.kinds[cell.kind] == "storm" and Cells.strength(cell, time) or 0
        if strength > 0 then list[#list + 1] = {cell = cell, strength = strength} end
    end
    return list
end

-- One thunderstorm discharges somewhere in its core.
local function within(strike, storm, index)
    local x, z = Cells.place(storm.cell, strike.time)
    local angle, radius = 2 * math.pi * chance(index, 2), 0.6 * storm.cell.radius * math.sqrt(chance(index, 3))
    strike.x, strike.z, strike.strength = x + radius * math.cos(angle), z + radius * math.sin(angle), storm.strength
end

-- A thunderstorm above the whole world repeats its strikes across the islands, and the nearest one counts.
local function anywhere(strike, climate, index, x, z)
    local spread = Lightning.spread
    strike.x, strike.z = nearest(spread * chance(index, 2), x), nearest(spread * chance(index, 3), z)
    strike.strength = (climate.base or climate.weather)[5] or 0
end

function Lightning.strike(climate, index, x, z)
    local strike = {time = (index + 0.72 * chance(index, 1)) * Lightning.interval,
                    power = 0.55 + 0.45 * chance(index, 4), again = chance(index, 5) < 0.6}
    local list = storms(climate, strike.time)
    if #list > 0 then
        within(strike, list[1 + math.floor(#list * chance(index, 6))], index)
    else
        anywhere(strike, climate, index, x, z)
    end
    strike.distance = math.sqrt((strike.x - x)^2 + (strike.z - z)^2)
    return strike
end

-- A bolt often discharges twice. The pause keeps every strike below three flashes per second.
local pause = 0.42
local function discharge(age)
    return age < 0 and 0 or math.exp(-9 * age)
end

-- One slow glow for people who do not want to see flashes.
local function glow(age)
    return age < 0 and 0 or 0.12 * math.min(1, age / 0.4) * math.exp(-2.4 * math.max(0, age - 0.4))
end

-- The place of the current strike and its light, nothing without a storm. The light fades with the storm and the way.
function Lightning.at(climate, x, z, calm)
    local strike = Lightning.strike(climate, math.floor(climate.seconds / Lightning.interval), x, z)
    if strike.strength <= 0 then return 0, 0, 0 end
    local age = climate.seconds - strike.time
    local light = calm and glow(age) or discharge(age) + (strike.again and 0.65 * discharge(age - pause) or 0)
    return strike.x, strike.z, strike.strength * strike.power * light / (1 + (strike.distance / 1800)^2)
end

-- Call back for every thunder that arrives after the first and up to the second moment.
function Lightning.thunder(climate, from, to, x, z, heard)
    local first = math.floor((from - 1.5 * Lightning.spread / Lightning.sound) / Lightning.interval)
    for index = first, math.floor(to / Lightning.interval) do
        local strike = Lightning.strike(climate, index, x, z)
        local arrival = strike.time + strike.distance / Lightning.sound
        if strike.strength > 0 and arrival > from and arrival <= to then heard(strike) end
    end
end

return Lightning
