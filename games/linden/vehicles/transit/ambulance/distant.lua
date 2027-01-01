local Body = require("games.linden.vehicles.transit.bodywork")
local shell = require("games.linden.vehicles.surfaces").shell
local face, glass, dark = Body.face, 0x1538596b, 0x1d3039

return function(g, t, paint, accent)
    g:box(0,0.711,0, 0.91,0.591,6.724,dark)
    g:box(0,0.641,3.407, 2.101,0.431,0.214,dark)
    g:box(0,1.99,1.1, 2.24,1.98,4.69,paint)
    g:box(0,0.585,0.057, 2.115,0.491,2.608,0x465860)
    g:box(0,0.653,-3.04, 2.134,0.73,0.89,paint)
    g:box(0,0.653,-1.438, 2.134,0.73,0.175,paint)
    g:box(0,3.05,-0.98, 1.82,0.14,0.24,0x2a63c9)
    shell(g, {{1.016,1.067,-3.479,-1.349,0.128}, {1.641,1.067,-3.378,-1.349,0.111,paint},
              {2.488,1.022,-3.195,-1.349,0.11,glass}, {t.roofY,0.986,-3.182,-1.361,0.125,paint}}, paint)
    face(g, 0,0.466,-3.493, 2.116,0.343,dark)
    face(g, 0,0.915,-3.496, 1.079,0.494,dark)
    face(g, 0,2.32,3.446, 1.6,0.42,0xa9c1c4)
    for s = -1, 1, 2 do
        Body.arch(g, t, s, -t.axle, 1.067, 0.29, 1.02, paint, 2)
        Body.arch(g, t, s, t.axle, 1.079, 0.33, 1.005, dark, 2)
        face(g, s*1.122,1.19,1.1, 4.6,0.12,accent,s)
        face(g, s*1.122,1.575,1.1, 4.6,0.06,0xe2593f,s)
        face(g, s*1.122,2.32,2.35, 0.78,0.56,0xa9c1c4,s)
        g:box(s*1.235,2.071,-3.057, 0.18,0.391,0.105,dark)
        face(g, s*t.lightX,t.lightY,t.lightZ, 0.254,0.12,0xe9efe3)
        face(g, s*t.tailX,t.tailY,t.tailZ, 0.238,0.154,0xc3362a)
    end
end
