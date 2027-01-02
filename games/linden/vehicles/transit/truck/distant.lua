local Body = require("games.linden.vehicles.transit.bodywork")
local shell = require("games.linden.vehicles.surfaces").shell
local face, glass, dark, metal = Body.face, 0x1538596b, 0x1d3039, 0xbac6c6

local function front(g, t, paint, accent)
    shell(g, {{0.95,1.066,-3.47,-1.34,0.16}, {1.57,1.063,-3.43,-1.34,0.16,paint}, {2.44,1.007,-3.215,-1.34,0.16,glass},
              {t.roofY,0.87,-3.08,-1.36,0.12,paint}}, paint)
    shell(g, {{0.3,1.05,-3.46,-2.57,0.16}, {0.84,1.066,-3.51,-2.57,0.16,dark}, {0.96,1.064,-3.47,-2.57,0.16,paint}}, dark)
    shell(g, {{2.5,0.99,-2.55,-1.31,0.2}, {2.8,1.0,-2.26,-1.31,0.2,paint}, {3.18,0.9,-1.74,-1.31,0.1,paint}}, paint)
    g:box(0,0.653,-1.44, 2.13,0.73,0.2,dark)
    face(g, 0,1.06,-3.475, 1.2,0.31,dark)
    face(g, 0,1.45,-3.46, 1.9,0.08,accent)
end

-- Keep the wheel cutouts and the gap between the cab and the box.
return function(g, t, paint, accent)
    g:box(0,0.711,0, 0.91,0.591,6.724,dark)
    g:box(0,2.13,1.1, 2.24,2.26,4.69,accent)
    g:box(0,0.63,0.15, 2.11,0.4,2.54,metal)
    g:box(0,0.6,3.43, 2.12,0.27,0.12,dark)
    face(g, 0,1.05,3.45, 2.2,0.1,metal)
    front(g, t, paint, accent)
    for s = -1, 1, 2 do
        Body.arch(g, t, s, -t.axle, 1.067, 0.29, 1.02, dark, 2)
        Body.arch(g, t, s, t.axle, 1.079, 0.33, 1.0, dark, 2)
        face(g, s*1.066,1.45,-2.35, 1.95,0.08,accent,s)
        face(g, s*1.123,1.05,1.1, 4.69,0.1,metal,s)
        face(g, s*1.126,1.62,1.1, 4.49,0.27,dark,s)
        face(g, s*1.126,1.805,1.1, 4.49,0.1,paint,s)
        Body.disc(g, s, s*1.126, 2.429, 1.1+1.51*s, 0.536, 8, 0xe8a739)
        face(g, s*1.132,2.25,1.1+1.51*s, 1.04,0.18,dark,s)
        face(g, s*1.126,2.36,1.1-s*0.634, 2.6,0.06,dark,s)
        face(g, s*0.13,2.12,3.455, 0.05,2.0,dark)
        g:box(s*1.235,2.0,-3.18, 0.2,0.46,0.1,paint)
        face(g, s*0.82,0.615,-3.515, 0.27,0.2,0xe9efe3)
        face(g, s*t.tailX,t.tailY,3.5, 0.28,0.15,0xc3362a)
    end
end
