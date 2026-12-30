-- Lightning follows from the shared clock alone, so everybody sees the same flash at the same place.
-- One strike falls in every interval. Its place repeats across the island, and the nearest one counts.
local Lightning = {interval = 6, spread = 4200, sound = 340}

local function chance(index, salt)
    return (math.sin(index * 12.9898 + salt * 78.233) * 43758.5453) % 1
end

local function nearest(place, viewer)
    return place + Lightning.spread * math.floor((viewer - place) / Lightning.spread + 0.5)
end

function Lightning.strike(index, x, z)
    local spread = Lightning.spread
    local strike = {
        time = (index + 0.72 * chance(index, 1)) * Lightning.interval,
        x = nearest(spread * chance(index, 2), x), z = nearest(spread * chance(index, 3), z),
        power = 0.55 + 0.45 * chance(index, 4), again = chance(index, 5) < 0.6,
    }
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

-- The place of the current strike and its light, nothing without a storm. The strength fades with the weather.
function Lightning.at(climate, x, z, calm)
    local storm = climate.weather[5] or 0
    if storm <= 0 then return 0, 0, 0 end
    local strike = Lightning.strike(math.floor(climate.seconds / Lightning.interval), x, z)
    local age = climate.seconds - strike.time
    local light = calm and glow(age) or discharge(age) + (strike.again and 0.65 * discharge(age - pause) or 0)
    return strike.x, strike.z, storm * strike.power * light / (1 + (strike.distance / 1800)^2)
end

-- Call back for every thunder that arrives after the first and up to the second moment.
function Lightning.thunder(from, to, x, z, heard)
    local first = math.floor((from - 1.5 * Lightning.spread / Lightning.sound) / Lightning.interval)
    for index = first, math.floor(to / Lightning.interval) do
        local strike = Lightning.strike(index, x, z)
        local arrival = strike.time + strike.distance / Lightning.sound
        if arrival > from and arrival <= to then heard(strike) end
    end
end

return Lightning
