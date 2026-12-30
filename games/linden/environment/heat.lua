-- How much the air shimmers above hot ground. Only the shared clock and weather decide, so everybody sees the same noon.
local Heat = {}

local function smooth(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

-- From about ten to two the sun stands high enough. Clouds, fog and wet ground take the heat away, and so does the wind
-- that comes with bad weather. Below zero nothing gets hot.
function Heat.noon(climate)
    if (climate.snow or 0) > 0 then return 0 end
    local clouds, rain, fog, wetness, storm = unpack(climate.weather)
    local sky = (1 - smooth((clouds - 0.2) / 0.4)) * (1 - smooth((fog - 0.05) / 0.25))
    return smooth((climate.sun[2] - 0.58) / 0.22) * sky * (1 - smooth(4 * wetness)) * (1 - math.min(1, rain + (storm or 0)))
end

-- Hot air out of a pipe or a chimney needs no sun, but rain and storm tear it apart.
function Heat.plume(climate)
    return 1 - smooth(1.6 * climate.weather[2] + (climate.weather[5] or 0))
end

return Heat
