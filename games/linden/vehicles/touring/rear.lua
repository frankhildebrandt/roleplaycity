local dark, red, ruby = 0x182329, 0xee3934, 0x971e2c
local glow, silver, amber = 0xff7959, 0xd5d9d4, 0xff9f31

-- Carry the wagon's upright lights from the hatch shoulder up both rear pillars.
local function upright(p)
    local s, x = p.spec, p.spec.width
    local low, top = s.waist+0.021, s.roofY-0.155
    local z = s.screen+0.012
    local a, b = {x-0.154,low,z}, {x-0.069,low,z}
    local c, d = {x-0.183,top,s.hatch+0.054}, {x-0.249,top,s.hatch+0.054}
    p:quad(a,b,c,d,ruby)
    if not p.near then return end
    p:quad({a[1]+0.022,low,z+0.005}, {b[1]-0.016,low,z+0.005},
        {c[1]-0.013,top,s.hatch+0.059}, {d[1]+0.016,top,s.hatch+0.059}, red)
    p:quad(b,{b[1]+0.004,low,z-0.041}, {c[1]+0.004,top,c[3]-0.037},c,red)
end

local function lamps(p)
    local s, w = p.spec, p.spec.width
    local x, y, z = s.tailX, s.tailY, s.tailZ
    local up = s.estate and 0.094 or s.sport and 0.086 or 0.044
    local inner = s.estate and 0.501 or s.sport and 0.361 or 0
    p:wrap(z-0.008,dark, {{inner,y-0.017,y+0.055}, {x-0.093,y-0.08,y+0.06},
        {w-0.14,y-0.076,y+0.071},
        {w+0.015,y+up-0.061,y+up+0.018,0.219}}, dark)
    p:wrap(z-0.004,ruby, {{inner,y-0.004,y+0.041}, {x-0.091,y-0.064,y+0.049},
        {w-0.14,y-0.063,y+0.057}, {w+0.016,y+up-0.047,y+up+0.004,0.207}})
    p:band(z,red, {{x-0.126,y-0.021,y+0.041}, {x-0.082,y-0.038,y+0.043},
        {x+0.085,y-0.038,y+0.043}, {w-0.144,y-0.018,y+0.044}})
    if s.estate then upright(p) end
    if not p.near then return end
    p:wrap(z+0.003,glow, {{inner+0.021,y+0.031,y+0.045}, {w-0.14,y+0.031,y+0.048},
        {w+0.017,y+up-0.031,y+up-0.019,0.196}})
    p:band(z,silver, {{x-0.074,y-0.064,y-0.044}, {x+0.043,y-0.064,y-0.044}})
    p:band(z,amber, {{x+0.044,y-0.064,y-0.044}, {w-0.141,y-0.061,y-0.039}})
end

local function hatch(p)
    local s = p.spec
    local z, y = s.rearZ, s.plateY
    local edge = s.sport and 0.425 or s.estate and 0.601 or 0.498
    local trim = s.sport and p.accent or 0xb9c7c9
    p:band(z+0.008,dark, {{0,y+0.075,y+0.114}, {0.269,y+0.077,y+0.108}, {0.349,y+0.094,y+0.109}}, dark)
    p:band(z+0.011,trim, {{0,y+0.104,y+0.125}, {0.272,y+0.1,y+0.12}, {0.347,y+0.1,y+0.112}})
    p:band(z-0.003,dark, {{0,y-0.099,y-0.088}, {edge-0.067,y-0.099,y-0.088}, {edge,y-0.035,y-0.023}})
    p:band(z-0.003,dark, {{edge-0.006,y-0.035,s.tailY-0.084}, {edge+0.005,y-0.026,s.tailY-0.084}})
    if s.estate then
        p.g:box(0,s.waist+0.048,s.screen+0.019, 0.707,0.023,0.035,dark,0,0,0.053)
        p.g:box(0,s.roofY-0.107,s.hatch+0.037, 0.41,0.022,0.049,red)
    elseif not s.sport then
        p.g:box(0,s.waist+0.042,s.screen-0.119, 0.41,0.022,0.079,red)
    end
end

return function(p)
    lamps(p)
    if p.near then hatch(p) end
end
