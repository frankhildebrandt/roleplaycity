local Foliage = require("games.linden.scenery.nature.foliage")
local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local Bloom = require("games.linden.scenery.planter.bloom")
local Pot = require("games.linden.scenery.planter.pot")
local leaf = require("games.linden.scenery.planter.leaf")
local cos, sin = math.cos, math.sin
local leaves = Materials.palette(Materials.leaves, {0x214732, 0x386340, 0x528147, 0x75a355, 0x96b95d})
local greens, stem = {0x47733f, 0x5a8a49, 0x6d9b50}, 0x55803f

-- Five shoots of uneven height lean apart around the middle. All sizes are in pot radii.
local function shoot(phase, i)
    local a = phase + 2.4*i + 0.3*sin(phase*3 + i)
    return a, 0.48 + 0.05*sin(a*3.1), 0.80 + 0.22*sin(phase*1.7 + i*2.1)
end

-- Raise a flower just clear of the leaves of its shoot. Its stem grows out of the earth, so no open end shows.
local function flower(g, x, y, z, r, phase, i, colors, near)
    local a, reach, height = shoot(phase, i)
    local u, v = r*cos(a), r*sin(a)
    local px, py, pz = x + (reach+0.23)*u, y + (height+0.31)*r, z + (reach+0.23)*v
    local rise, size = 0.89 + 0.06*sin(a*5.3), r * (0.205 + 0.02*sin(a*7))
    if not near then return Bloom.far(g, px,py,pz, a, rise, size, colors) end
    local ex, ey, ez = Bloom.open(g, px,py,pz, a, rise, size, colors)
    Wood.branch(g, x+reach*0.6*u,y-0.1*r,z+reach*0.6*v, ex,ey,ez, r*0.05, stem)
end

local function bud(g, x, y, z, r, phase, i, colors)
    local a, reach, height = shoot(phase, i)
    local b = a + 0.8
    local ex, ey, ez = Bloom.bud(g, x+0.6*r*cos(b),y+(height+0.26)*r,z+0.6*r*sin(b), b, 0.85, r*0.17, colors)
    Wood.branch(g, x+reach*r*cos(a),y-0.1*r,z+reach*r*sin(a), ex,ey,ez, r*0.04, stem)
end

-- Overlapping sprays cover the shoots. Folded leaves break up their outline above and lie across the rim below.
local function foliage(g, x, y, z, r, phase, near)
    for i = 1, 5 do
        local a, reach, height = shoot(phase, i)
        local px, pz = x + reach*r*cos(a), z + reach*r*sin(a)
        Foliage.spray(g, px,y+height*0.40*r,pz, r*0.57,r*height*0.60, a, leaves, 2+i%3, near and 15 or 4)
        if near then
            leaf(g, px,y+height*0.93*r,pz, a-0.9, r*0.36, 0.25, greens[1+i%3])
            local b = a + 0.5
            leaf(g, x+0.60*r*cos(b),y+0.12*r,z+0.60*r*sin(b), b, r*0.45, 0.12, greens[1+(i+1)%3])
        end
    end
end

-- Indoor pots stay still and green. Outdoors only the plant above the earth shares a wind root.
return function(g, x, y, z, scale, seed, detail)
    local r, near = 0.36 * scale, not detail or detail == 0
    if near then Pot.near(g, x,y,z, r) else Pot.far(g, x,y,z, r) end
    local base, phase = y + r * 1.51, seed or 0
    if seed then g:plant(x, base, z, 1.71*r, 1.3) end
    foliage(g, x,base,z, r, phase, near)
    if not seed then return end
    local colors = Bloom.varieties[phase % #Bloom.varieties + 1]
    for i = 1, 5 do flower(g, x,base,z, r, phase, i, colors, near) end
    for i = 1, near and 2 or 0 do bud(g, x,base,z, r, phase, 2*i, colors) end
    g:still()
end
