-- The colour mood of the finished picture. Each entry shifts a neutral look, scaled by how much it applies now.
-- "shadows" and "lights" add red, green and blue to the dark and bright tones, "exposure" doubles the light at one.
-- "glow" adds to the strength of the light that spills over bright things, "threshold" to the light it takes.
local Look = {}
local neutral = {shadows = {0, 0, 0}, lights = {0, 0, 0}, saturation = 0, contrast = 0, exposure = 0,
                 glow = 0, threshold = 0}

-- A sunlit wall stays below the threshold by day, a lit sign rises above it once the lamps are on.
Look.glow = {strength = 0.14, day = 3.2, night = 1.3}

Look.times = {
    day = {shadows = {-0.004, 0, 0.008}, lights = {0.010, 0.004, -0.010}, saturation = 0.06, contrast = 0.12},
    low = {shadows = {-0.004, -0.008, 0.026}, lights = {0.050, 0.010, -0.045}, saturation = 0.10, contrast = 0.10},
    night = {shadows = {-0.004, 0.004, 0.020}, lights = {0.022, 0.006, -0.020}, saturation = 0.08, contrast = 0.04,
             exposure = 0.10},
}
Look.weather = {
    {shadows = {0, 0.002, 0.004}, lights = {-0.006, 0, 0.008}, saturation = -0.07, contrast = -0.03},
    {shadows = {-0.006, 0.004, 0.010}, lights = {-0.012, 0.002, 0.012}, saturation = -0.05, contrast = 0.04,
     glow = 0.03},
    {shadows = {0.004, 0.006, 0.008}, lights = {-0.008, 0, 0.006}, saturation = -0.14, contrast = -0.10,
     glow = 0.09, threshold = -0.15},
    {},
    {shadows = {-0.004, 0.002, 0.010}, lights = {-0.006, 0.002, 0.004}, saturation = -0.03, contrast = 0.05},
}
-- Reach in metres. The mood of a place fades in over its outer half.
Look.places = {
    {name = "Lindenholm", x = 0, z = 0, reach = 700, lights = {0.008, 0.002, -0.006}, saturation = 0.03},
    {name = "Nordkap", x = -941, z = -6582, reach = 700, shadows = {-0.010, 0.002, 0.014},
     lights = {-0.010, 0, 0.010}, saturation = -0.08, contrast = 0.06, glow = 0.03},
    {name = "Bergland", x = -1500, z = -3750, reach = 1300, shadows = {-0.006, 0.002, 0.010},
     lights = {0, 0.002, 0.004}, contrast = 0.06},
    {name = "Tannengrund", x = -2894, z = -2680, reach = 700, shadows = {-0.010, 0.008, -0.002},
     lights = {0.004, 0.008, -0.010}, saturation = 0.04, contrast = 0.05},
    {name = "Westhafen", x = -3582, z = -694, reach = 600, shadows = {-0.008, 0.004, 0.010}, saturation = -0.05},
    {name = "Oststrand", x = 3233, z = -2084, reach = 700, lights = {0.022, 0.010, -0.014}, saturation = 0.08},
    {name = "Salzmarsch", x = 864, z = 1606, reach = 800, lights = {0.012, 0.010, -0.014}, saturation = -0.04},
    {name = "Südhafen", x = 426, z = 3574, reach = 700, shadows = {-0.010, 0.006, 0.012},
     lights = {0.012, 0.004, -0.008}, contrast = 0.04},
}

local function smooth(low, high, value)
    local t = math.min(1, math.max(0, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)
end

local function shift(look, change, amount)
    if amount <= 0 then return end
    for key, value in pairs(neutral) do
        if type(value) == "table" then
            for i = 1, 3 do look[key][i] = look[key][i] + amount * (change[key] and change[key][i] or 0) end
        else
            look[key] = look[key] + amount * (change[key] or 0)
        end
    end
end

-- Time, weather and place all change continuously, so the mood never jumps while somebody walks or waits.
function Look.at(climate, x, z)
    local look = {shadows = {0, 0, 0}, lights = {0, 0, 0}, saturation = 0, contrast = 0, exposure = 0,
                  glow = Look.glow.strength,
                  threshold = Look.glow.day + (Look.glow.night - Look.glow.day) * climate.lamps}
    local height, clouds = climate.sun[2], climate.weather[1]
    local night = 1 - smooth(-0.14, 0.02, height)
    local day = smooth(0.12, 0.42, height)
    shift(look, Look.times.night, night)
    shift(look, Look.times.day, day)
    shift(look, Look.times.low, (1 - night - day) * (1 - 0.8 * clouds))
    if climate.mood then shift(look, climate.mood.look, (1 - 0.6 * night) * (1 - clouds)) end
    for i, change in ipairs(Look.weather) do shift(look, change, climate.weather[i] or 0) end
    for _, place in ipairs(Look.places) do
        local distance = math.sqrt((x - place.x)^2 + (z - place.z)^2)
        shift(look, place, 1 - smooth(0.5 * place.reach, place.reach, distance))
    end
    return look
end

return Look
