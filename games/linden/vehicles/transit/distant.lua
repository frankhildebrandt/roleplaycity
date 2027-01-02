local Body = require("games.linden.vehicles.transit.bodywork")
local shell = require("games.linden.vehicles.surfaces").shell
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

-- Keep the wheel cutouts and the gap between the cab and the high-sided box.
function Distant.truck(g, t, paint, accent)
    g:box(0,0.711,0, 0.91,0.591,6.724,dark)
    g:box(0,0.641,3.407, 2.101,0.431,0.214,dark)
    g:box(0,2.13,1.1, 2.24,2.26,4.69,accent)
    g:box(0,0.585,0.057, 2.115,0.491,2.608,0x465860)
    g:box(0,0.653,-3.04, 2.134,0.73,0.89,paint)
    g:box(0,0.653,-1.438, 2.134,0.73,0.175,paint)
    shell(g, {{1.016,1.067,-3.479,-1.349,0.128}, {1.641,1.067,-3.378,-1.349,0.111,paint},
              {2.488,1.022,-3.195,-1.349,0.11,glass}, {t.roofY,0.986,-3.182,-1.361,0.125,paint}}, paint)
    shell(g, {{2.621,0.964,-2.523,-1.384,0.121}, {3.113,0.954,-1.756,-1.355,0.083,paint}}, paint)
    face(g, 0,0.466,-3.493, 2.116,0.343,dark)
    face(g, 0,0.915,-3.496, 1.079,0.494,dark)
    for s = -1, 1, 2 do
        Body.arch(g, t, s, -t.axle, 1.067, 0.29, 1.02, paint, 2)
        Body.arch(g, t, s, t.axle, 1.079, 0.33, 1.005, dark, 2)
        face(g, s*1.133,1.652,1.08, 4.494,0.32,dark,s)
        face(g, s*1.134,1.865,1.08, 4.494,0.103,paint,s)
        Body.disc(g, s, s*1.136, 2.425, 1.08+1.51*s, 0.536, 8, 0xe8a739)
        face(g, s*1.143,2.252,1.08+1.51*s, 1.044,0.175,dark,s)
        face(g, s*0.306,2.11,3.469, 0.05,2.022,dark)
        mirror(g, s, 1.235, 2.071, -3.057)
        lamps(g, t, s)
    end
end

return Distant
