local M = require("games.linden.scenery.materials")
local Basins = {}
local pi, sin, cos = math.pi, math.sin, math.cos
local granite, joint = M.rock + 0x7f807b, M.concrete + 0x494944
local copper, bronze, brass = M.iron + 0x395950, M.iron + 0x423e32, 0xbc9047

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

-- Each quadrant streams with its own cell. The wall doubles as a seat-height parapet.
function Basins.reservoir(k, cx, cz)
    local offset = cx > 0 and (cz > -96 and 0 or 24) or (cz > -96 and 72 or 48)
    for i = offset, offset+23 do
        local a, b = i*pi/48, (i+1)*pi/48
        local u, v, s, t = sin(a), cos(a), sin(b), cos(b)
        k:tri(0,0.038,0, 43.5*u,0.038,43.5*v, 43.5*s,0.038,43.5*t, M.gravel+0x9f907c)
        k:tri(0,0.29,0, 38*u,0.29,38*v, 38*s,0.29,38*t, 0x03335154)
        local wall = k:at(0,0,0,(i+0.5)*3.75)
        wall:box(0,0.29,37.66, 2.5,0.58,0.65,joint)
        if k.detail < 2 then
            wall:box(0,0.59,37.66, 2.451,0.144,0.735,granite)
            wall:box(0,0.78,37.47, 2.46,0.061,0.069,bronze)
            wall:box(0,1.08,37.47, 2.46,0.079,0.079,bronze)
            wall:post(0,0.65,37.47, 0.056,0.49,bronze)
        end
    end
end

local function jet(k)
    local u, y = 0.98, 1.49
    for j = 1, 10 do
        local t = j/10
        local x, h = 0.98+3.46*t, 1.49+5.4*t-6.49*t*t
        k:rod(u,y,0, x,h,0, 0.036,0x0392afb0,4)
        u, y = x, h
    end
    k:oval(u,y,0,0.26,0.08,0.18,7,0xb3c5bf)
end

-- Swept ribs of the lantern rise above a stepped cast-bronze bowl.
function Basins.fountain(k)
    k:post(0,-0.05,0, 17.5,0.084,M.pavers+0x62584d,17.5,48)
    k:post(0,0.033,0, 16.4,0.008,M.flags+0x928879,16.4,48)
    k:post(0,0,0, 5.36,0.39,joint,5.25,40)
    k:post(0,0.39,0, 5.1,0.012,0x033d6665,5.1,40)
    k:post(0,0.4,0, 1.82,0.64,granite,1.33,16)
    k:post(0,1.01,0, 1.33,0.78,bronze,0.93,16)
    k:post(0,1.79,0, 1.28,1.15,copper,0.53,12)
    k:post(0,2.88,0, 0.55,0.67,bronze,2.29,24)
    k:post(0,3.54,0, 2.29,0.15,brass,2.32,24)
    k:post(0,3.66,0, 0.77,0.52,copper,0.59,8)
    k:post(0,4.1,0, 0.22,3.13,bronze,0.17,8)
    k:ball(0,7.49,0,0.54,brass)
    k:post(0,7.85,0, 0.18,1.42,bronze,0.011,6)
    for i = 1, 8 do
        local rib = k:at(0,0,0,i*45)
        rib:cord(0.103,copper,{0.53,4,0, 1.17,5.5,0, 0.78,6.52,0, 0.18,7.33,0})
        if k.detail == 0 then jet(rib) end
    end
    for i = 1, 40 do
        k:at(0,0,0,i*9):box(0,0.493,5.09, 0.796,0.248,0.52,granite)
    end
end

return Basins
