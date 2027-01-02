local Body = require("games.linden.vehicles.transit.bodywork")
local shell = require("games.linden.vehicles.surfaces").shell
local destination = require("games.linden.vehicles.transit.destination")
local Distant = {}
local face, glass, dark = Body.face, 0x1538596b, 0x1d3039

local function lamps(g, t, s)
    face(g, s*t.lightX,t.lightY,t.lightZ, 0.254,0.12,0xe9efe3)
    face(g, s*t.tailX,t.tailY,t.tailZ, 0.238,0.154,0xc3362a)
end

local function mirror(g, s, x, y, z)
    g:box(s*x,y,z, 0.18,0.391,0.105,dark)
    g:box(s*(x-0.18),y-0.135,z, 0.334,0.038,0.07,dark)
end

function Distant.bus(g, t, paint, accent, display)
    g:box(0,0.649,0, 2.33,0.76,3.33,paint)
    g:box(0,0.645,-3.441, 2.33,0.769,1.492,paint)
    g:box(0,0.645,3.442, 2.33,0.769,1.494,paint)
    shell(g, {{1.023,1.165,-4.186,4.175,0.148}, {2.358,1.152,-4.041,4.154,0.17,glass},
              {2.673,1.161,-4.069,4.159,0.17,dark}, {2.827,1.04,-3.969,4.09,0.181,accent}}, glass)
    g:box(0,2.909,0.926, 1.447,0.228,3.104,0x43575d)
    face(g, 0,0.752,-4.213, 2.283,0.312,accent)
    face(g, 0,1.174,4.196, 2.07,0.268,accent)
    face(g, 0,0.741,4.204, 1.249,0.329,dark)
    destination(g, 2, display)
    for s = -1, 1, 2 do
        for a = -1, 1, 2 do Body.arch(g, t, s, a*t.axle, 1.165, 0.265, 1.03, paint, 2) end
        for _, z in ipairs({-2.774, -1.636, 0.138, 1.587, 2.717}) do
            face(g, s*1.18,1.69,z, 0.096,1.331,dark,s)
        end
        face(g, s*1.176,1.706,3.837, 0.422,1.409,paint,s)
        face(g, s*1.179,0.987,0, 8.07,0.05,accent,s)
        face(g, s*t.lightX,0.753,-4.227, 0.385,0.254,dark)
        face(g, s*t.tailX,0.808,4.234, 0.26,0.511,dark)
        mirror(g, s, 1.26, 1.941, -3.89)
        lamps(g, t, s)
    end
    for _, z in ipairs({-3.348, 0.866}) do face(g, 1.183,0.673,z, 1.213,0.817,dark,1) end
end

return Distant
