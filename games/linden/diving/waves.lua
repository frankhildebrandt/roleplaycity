local Terrain = require("games.linden.island.terrain")
local shore = require("games.linden.island.shore")
local exposure = require("games.linden.island.exposure")
local Cells = require("games.linden.environment.cells")
local min, max, sin, cos, sqrt = math.min, math.max, math.sin, math.cos, math.sqrt

-- The near-field height terms of sea_waves.glsl, without the lighting derivatives.
local trains = {
    {-0.9600, 0.2800, 0.1208, 1.0887, 0.42, 0.16}, {-0.9989, -0.0478, 0.1904, 1.3667, 0.24, 0.17},
    {-0.7162, 0.6979, 0.3307, 1.8011, 0.06, 0.27}, {-0.8931, -0.4499, 0.5027, 2.2206, 0, 0.19},
    {-0.2880, 0.9576, 0.7570, 2.7251, 0, 0.12},
}

local function smooth(a, b, x)
    local t = max(0, min(1, (x-a)/(b-a)))
    return t*t*(3-2*t)
end

local function surf(x, z, t, d, power)
    local bend = 0.30*sin(0.0175*x + 1.3*sin(0.012*z)) + 0.24*sin(0.0244*z - 0.0103*x)
    local cycle = (t + 2.41*(sqrt(d+2) - 1.414))/7.4 + bend
    local n, phase = math.floor(cycle), cycle%1
    local swell = power*(1 + 0.35*math.exp(-0.04*d))*(1-smooth(90, 205, d))
    local strength = 0.64 + 0.36*sin(2.4*n)*sin(0.77*n + 1)
    local a, b = swell*strength*(0.78 + 0.22*sin(0.041*x + 0.033*z + 1.9*n)), 0.060*d + 0.05
    local height = a*b/sqrt(sqrt(a^4 + b^4))
    local mean = 0.5*swell*b/sqrt(0.25*swell*swell + b*b)
    local front = 0.19 + 0.25*smooth(8, 70, d)
    local u = phase < front and phase/front or (1-phase)/(1-front)
    return height*(u*u*(3-2*u))^2 - 0.3*mean
end

-- Interpolate the same three vertices as the water grid. The weather of the place hardly differs between them.
-- Physics uses the stable still level.
return function(x, z, climate)
    if not climate then return 0 end
    local w, t = Cells.at(climate, x, z), climate.seconds
    local swell = min(1, 0.33 + 0.20*w[1] + 0.32*w[2] + 0.15*w[4])
    local wind = min(1, 0.13 + 0.34*w[1]*(1 - 0.65*w[3]) + 0.64*w[2])
    return Terrain.interpolate(x, z, function(u, v)
        local d = max(0, -shore(u, v))
        local open = d >= 215 and Terrain.level(u, v) == Terrain.sea and 1 or exposure(u, v)
        open = math.floor(open*255 + 0.5)/255
        local sum = 0
        for _, wave in ipairs(trains) do
            local height = wave[5]*swell + wave[6]*wind
            local phase = wave[3]*(wave[1]*u + wave[2]*v) - wave[4]*t
            sum = sum + height*(cos(phase) + 0.9*height*wave[3]*cos(2*phase))
        end
        local share = (0.10 + 0.90*smooth(35, 170, d))*smooth(1, 26, d)
        return sum*open*share + surf(u, v, t, d, (0.02 + 1.28*swell)*open)
    end)
end
