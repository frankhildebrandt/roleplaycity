local dark, rim, silver = 0x182329, 0x52636c, 0xd5d9d4
local glass, white, amber = 0x15769aa8, 0xe7f5f4, 0xff9f31

-- Tile both projectors into the lens so the live light sits on a single flat plane.
local function lens(p, x, y, z)
    if not p.near then
        p:band(z,glass, {{x-0.111,y-0.018,y+0.04}, {x-0.086,y-0.042,y+0.04}, {x+0.1,y-0.042,y+0.04}})
        return
    end
    local function strip(a, b, low, high, color)
        p:band(z,color, {{x+a,y+low,y+high}, {x+b,y+low,y+high}})
    end
    p:band(z,glass, {{x-0.111,y-0.018,y+0.04}, {x-0.083,y-0.042,y+0.04}})
    strip(0.08,0.1,-0.042,0.04,glass)
    strip(-0.083,0.08,-0.042,-0.022,glass)
    strip(-0.083,0.08,0.023,0.04,glass)
    strip(-0.083,-0.013,-0.022,0.023,0xb2cbd5)
    strip(-0.013,0.01,-0.022,0.023,glass)
    strip(0.01,0.08,-0.022,0.023,0xb2cbd5)
end

local function headlamps(p)
    local s, w = p.spec, p.spec.width
    local x, y, z = s.lightX, s.lightY, s.lightZ
    local lift = s.sport and 0.118 or s.estate and 0.022 or 0.076
    local tip = s.sport and 0.266 or s.estate and 0.182 or 0.222
    local inner = s.estate and 0.114 or 0.172
    p:wrap(z+0.007,dark, {{x-inner,y-(s.sport and 0.008 or 0.059),y+0.075}, {x-0.094,y-0.073,y+0.077},
        {w-0.14,y-0.068,y+0.08},
        {w+0.012,y+lift-0.042,y+lift+0.012,tip}}, dark)
    lens(p,x,y,z)
    p:wrap(z-0.002,white, {{x-inner+0.008,y+0.042,y+0.064}, {w-0.14,y+0.038,y+0.062},
        {w+0.014,y+lift-0.022,y+lift-0.008,tip-0.01}})
    if not p.near then return end
    p:band(z,amber, {{x+0.108,y-0.029,y-0.004}, {w-0.14,y-0.026,y+0.001}, {w-0.068,y-0.008,y+0.014,0.017}})
    p:band(z-0.003,silver, {{x-0.108,y-0.039,y-0.022}, {x-0.081,y-0.05,y-0.037}, {x+0.094,y-0.05,y-0.034}})
end

local function compact(p, z, y)
    p:band(z,dark, {{0,y-0.101,y+0.062}, {0.259,y-0.096,y+0.057}, {0.446,y-0.013,y+0.069}}, rim)
    p:wrap(z,dark, {{0.282,0.249,0.46}, {0.573,0.26,0.499}, {0.703,0.306,0.529},
        {0.849,0.397,0.497,0.119}}, rim)
    if p.near then
        for i = 0, 2 do
            local h = 0.281+i*0.052
            p:band(z-0.005,rim, {{0.332,h,h+0.022}, {0.551,h+0.026,h+0.048}, {0.694-i*0.032,h+0.097,h+0.116}})
        end
        p:band(z-0.004,p.accent, {{0.082,y-0.024,y-0.002}, {0.347,y+0.011,y+0.029}})
    end
end

local function sedan(p, z, y)
    local base = p.spec.plateY+0.079
    p:band(z,p.accent, {{0,base,y+0.085}, {0.348,base,y+0.075}, {0.445,base+0.052,y+0.06}}, rim)
    p:band(z-0.004,dark, {{0,base+0.013,y+0.068}, {0.347,base+0.013,y+0.06}, {0.424,base+0.061,y+0.047}})
    p:band(z,dark, {{0.342,0.323,0.401}, {0.683,0.339,0.478}, {0.782,0.357,0.502}}, rim)
    if not p.near then return end
    for i = 0, 3 do
        local h = base+0.031+i*0.033
        p:band(z-0.008,silver, {{0,h,h+0.009}, {0.352+0.012*i,h,h+0.009}})
    end
    p:band(z-0.005,p.accent, {{0.418,0.353,0.367}, {0.744,0.397,0.422}})
end

local function wagon(p, z, y)
    p:band(z,dark, {{0,y-0.116,y+0.094}, {0.443,y-0.116,y+0.094}, {0.562,y-0.061,y+0.087}}, rim)
    p:band(z-0.004,p.accent, {{0,y+0.068,y+0.091}, {0.541,y+0.064,y+0.084}})
    p:band(z,dark, {{0.321,0.335,0.448}, {0.579,0.337,0.47}, {0.711,0.338,0.561},
        {0.805,0.343,0.565}}, rim)
    if not p.near then return end
    for i = 0, 5 do
        local u = 0.081+i*0.073
        p:band(z-0.007,rim, {{u,y-0.092,y+0.047}, {u+0.025,y-0.092,y+0.047}})
    end
    p:band(z-0.008,p.accent, {{0.597,0.356,0.382}, {0.706,0.356,0.478}, {0.749,0.368,0.529}})
    p:band(z-0.01,white, {{0.692,0.394,0.427}, {0.775,0.394,0.427}})
end

return function(p)
    local s = p.spec
    local grille = s.sport and compact or s.estate and wagon or sedan
    grille(p,s.frontZ-0.007,s.lightY)
    headlamps(p)
end
