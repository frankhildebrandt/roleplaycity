local M = require("games.linden.scenery.materials")
local pi, sin, cos = math.pi, math.sin, math.cos
local granite, joint = M.rock + 0x7f807b, M.concrete + 0x494944
local bronze = M.iron + 0x423e32
local lime = M.concrete + 0xada793
local walk = {radius = 43.5, sides = 96, top = 0.038, color = M.gravel+0x9f907c}
local Basins = {walk = walk}

-- Overlapping chords fill the pool without a square invisible wall at its corners.
function Basins.populate(cell, x, z, radius)
    local half = pi/32
    for i = 0, 15 do
        local a = i*pi/16
        cell.solids[#cell.solids+1] = {
            x = x, z = z, w = 2*radius*sin(half), d = 2*radius*cos(half),
            cos = cos(a), sin = sin(a), h = 0.63,
        }
    end
end

-- Scale collects at the waterline and runs down the dry side under leaking joints.
local function limescale(wall, i)
    local seed = i*(5*i+29)%97
    if seed >= 16 then return end
    local z = 37.33
    wall:tri(-1.19,0.291,z, -1.19,0.329+seed*0.004,z, -0.98,0.319,z, lime)
    wall:tri(-1.19,0.291,z, -0.98,0.319,z, -0.7+seed*0.08,0.291,z, lime)
    wall:tri(-1.23,0.518,37.99, -1.2,0.39-seed*0.014,37.99, -1.09,0.518,37.99, lime)
end

-- Each quadrant streams with its own cell. The wall doubles as a seat-height parapet.
function Basins.reservoir(k, cx, cz)
    local offset = cx > 0 and (cz > -96 and 0 or 24) or (cz > -96 and 72 or 48)
    for i = offset, offset+23 do
        local a, b = i*pi/48, (i+1)*pi/48
        local u, v, s, t = sin(a), cos(a), sin(b), cos(b)
        k:tri(0,walk.top,0, walk.radius*u,walk.top,walk.radius*v, walk.radius*s,walk.top,walk.radius*t, walk.color)
        k:tri(0,0.29,0, 38*u,0.29,38*v, 38*s,0.29,38*t, 0x03335154)
        local wall = k:at(0,0,0,(i+0.5)*3.75)
        wall:box(0,0.29,37.66, 2.5,0.58,0.65,joint)
        if k.detail < 2 then
            wall:box(0,0.59,37.66, 2.451,0.144,0.735,granite)
            wall:box(0,0.78,37.47, 2.46,0.061,0.069,bronze)
            wall:box(0,1.08,37.47, 2.46,0.079,0.079,bronze)
            wall:post(0,0.65,37.47, 0.056,0.49,bronze)
            if k.detail == 0 then limescale(wall,i) end
        end
    end
end

return Basins
