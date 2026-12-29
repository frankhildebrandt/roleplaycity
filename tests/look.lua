local Look = require("games.linden.environment.look")
local Environment = require("games.linden.environment")
local Weather = require("games.linden.environment.weather")
local Schedule = require("games.linden.environment.config")
local Atlas = require("games.linden.island.atlas")

local function numbers(look)
    local s, l = look.shadows, look.lights
    return {s[1], s[2], s[3], l[1], l[2], l[3], look.saturation, look.contrast, look.exposure, look.glow}
end

local function distance(a, b)
    a, b = numbers(a), numbers(b)
    local most = 0
    for i = 1, #a do most = math.max(most, math.abs(a[i] - b[i])) end
    return most
end

local function climate(hour, sky)
    local weather = Weather.new(Schedule.weather)
    weather:set(sky, 0, 0)
    return Environment.preview(hour, 0, weather:read(1))
end

-- Walking, driving and waiting must never show a step. Two minutes are one second of the shortest usual day.
for _, sky in ipairs({"sun", "clouds", "rain", "fog", "storm"}) do
    local last = Look.at(climate(0, sky), 0, 0)
    for minute = 2, 1440, 2 do
        local look = Look.at(climate(minute / 60, sky), 0, 0)
        assert(distance(last, look) < 0.012, sky .. " jumps at minute " .. minute)
        assert(math.abs(look.threshold - last.threshold) < 0.25 and look.threshold > 1)
        assert(math.abs(look.saturation) < 0.4 and look.contrast > -0.2 and look.contrast < 0.35)
        last = look
    end
end
local noon = climate(12, "sun")
for _, stop in ipairs(Atlas.stops) do
    local last = Look.at(noon, stop.x - 1500, stop.z)
    for x = -1490, 1500, 10 do
        local look = Look.at(noon, stop.x + x, stop.z)
        assert(distance(last, look) < 0.006, stop.name .. " has a visible border")
        last = look
    end
end

-- Every hour, weather and region keeps its own character. The night may only get brighter.
local town = Look.at(noon, 0, 0)
assert(distance(town, Look.at(climate(17.5, "sun"), 0, 0)) > 0.02)
assert(distance(town, Look.at(climate(12, "fog"), 0, 0)) > 0.05)
assert(distance(town, Look.at(noon, 3233, -2084)) > 0.01 and distance(town, Look.at(noon, -941, -6582)) > 0.01)
for _, sky in ipairs({"sun", "clouds", "rain", "fog", "storm"}) do
    for hour = 21, 28 do
        local night = Look.at(climate(hour % 24, sky), 0, 0)
        assert(night.exposure >= 0.09 and night.contrast <= 0.1, "Dark streets need their light")
    end
end

-- Lamps spill more light over damp air, and by day a white wall never starts to glow.
local dry, damp = Look.at(climate(22, "sun"), 0, 0), Look.at(climate(22, "fog"), 0, 0)
assert(damp.glow > dry.glow + 0.05 and damp.threshold < dry.threshold)
assert(Look.at(climate(22, "fog"), -941, -6582).glow > damp.glow)
assert(town.threshold > 3 and town.glow < 0.16)
