local Body = require("games.linden.vehicles.transit.bodywork")
local shell = require("games.linden.vehicles.surfaces").shell
local face, glass, dark, tinted, blue = Body.face, 0x1538596b, 0x1d3039, 0x27343a, 0x2450b4

-- The cab with its bonnet, the windows above it and the hood that belongs to the box.
local function front(g, paint)
    shell(g, {{0.94,1.06,-3.48,-1.34,0.2}, {1.24,1.06,-3.42,-1.34,0.2,paint}, {1.66,1.045,-3.2,-1.34,0.2,paint},
              {2.4,0.965,-2.89,-1.34,0.2,glass}, {2.6,0.86,-2.76,-1.34,0.12,paint}}, paint)
    shell(g, {{0.3,1.05,-3.5,-2.57,0.2}, {0.6,1.065,-3.52,-2.57,0.2,dark}, {0.95,1.065,-3.485,-2.57,0.2,paint}}, paint)
    g:box(0,0.68,-1.45, 2.12,0.7,0.22,paint)
    shell(g, {{2.58,1.1,-2.64,-1.2,0.25}, {2.7,1.12,-2.66,-1.2,0.25,paint}, {2.88,1.12,-2.57,-1.2,0.25,blue},
              {2.99,1.03,-2.46,-1.2,0.2,paint}}, paint)
    face(g, 0,2.79,-2.67, 1.4,0.2,paint)
    face(g, 0,1.0,-3.505, 1.1,0.32,dark)
end

-- The rear doors are drawn by fittings.lua at every distance.
local function rear(g, paint)
    g:box(0,1.96,1.1, 2.24,2.0,4.69,paint)
    g:box(0,0.68,0.16, 2.24,0.56,2.8,paint)
    g:box(0,0.68,3.0, 2.24,0.56,0.89,paint)
    g:box(0,0.47,3.03, 2.22,0.12,0.95,dark)
    g:box(0,0.47,0.16, 2.25,0.12,2.8,dark)
    g:box(0,2.975,3.3, 2.18,0.13,0.33,paint)
    face(g, 0,2.97,3.47, 2.1,0.09,blue)
    face(g, 0,2.97,3.475, 1.25,0.09,0xa81f19)
end

return function(g, t, paint, accent)
    g:box(0,0.711,0, 0.91,0.591,6.724,dark)
    front(g, paint)
    rear(g, paint)
    for s = -1, 1, 2 do
        Body.arch(g, t, s, -t.axle, 1.067, 0.29, 1.02, paint, 2)
        Body.arch(g, t, s, t.axle, 1.1, 0.33, 1.005, paint, 2)
        face(g, s*1.122,1.19,1.1, 4.6,0.12,accent,s)
        face(g, s*1.122,1.575,1.1, 4.6,0.06,0xe2593f,s)
        face(g, s*1.122,2.37,0.85, 1.1,0.07,accent,s)
        face(g, s*1.122,2.32,2.35, 0.76,0.54,tinted,s)
        g:box(s*1.245,1.93,-3.1, 0.17,0.4,0.1,dark)
        face(g, s*0.84,1.01,-3.5, 0.28,0.24,0xcfd6d6)
        face(g, s*t.tailX,0.84,t.tailZ, 0.2,0.28,0xc3362a)
    end
end
