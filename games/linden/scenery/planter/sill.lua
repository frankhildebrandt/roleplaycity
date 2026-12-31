local Foliage = require("games.linden.scenery.nature.foliage")
local Bloom = require("games.linden.scenery.planter.bloom")
local Geranium = require("games.linden.scenery.planter.geranium")
local Wood = require("games.linden.scenery.nature.wood")
local leaf = require("games.linden.scenery.planter.leaf")
local sin, floor, pi = math.sin, math.floor, math.pi
local stem = 0x5f7f3d
local kinds = {}

-- Small geranium heads keep some closed buds.
function kinds.geranium(g, foot, at, a, r, _, colors)
    Geranium.head(g, foot, at.x,at.y,at.z, a, r, true, colors)
end

-- Two of three petunias are open, the third is a bud.
function kinds.petunia(g, foot, at, a, r, young, colors)
    local shape = young and Bloom.bud or Bloom.open
    local x, y, z = shape(g, at.x,at.y,at.z, a, 0.62, young and 0.8*r or r, colors)
    Wood.branch(g, foot.x,foot.y,foot.z, x,y,z, 0.13*r, stem)
end

-- Flowers lean over the street between their leaves. Their stems start below the earth. Buds vanish in the distance.
local function flowers(k, width, plan, phase)
    local n, turn, near = plan.heads, floor(phase), k.detail == 0
    for i = 1, n do
        local p = phase + i*1.9
        local u = (width - 0.16) * ((i-0.5)/n - 0.5) + 0.04*sin(p*1.7)
        local reach, height = 0.09 + 0.05*sin(p*2.3), 0.255 + 0.05*sin(p*3.1)
        local a = pi/2 + 0.75*sin(p*1.3) - k.yaw
        local at = k:at(u + 0.03*sin(p*5), height, reach)
        local colors = plan.colors[(turn + (i%3 == 0 and 1 or 0)) % #plan.colors + 1]
        local young = plan.kind == "petunia" and (i + turn)%3 == 0
        if near then
            kinds[plan.kind](k.g, k:at(u,-0.035,0.02), at, a, plan.size, young, colors)
        elseif not young then
            Bloom.far(k.g, at.x,at.y,at.z, a, 0.62, 1.1*plan.size, colors)
        end
    end
end

-- Leaves cover the earth. Longer ones bend over the front edge.
local function foliage(k, width, plan, phase)
    local n, near = plan.sprays, k.detail == 0
    local reach = math.min(plan.reach, 0.95*width/n)
    for i = 1, n do
        local p = phase + i*2.7
        local at = k:at((width - 1.5*reach) * ((i-0.5)/n - 0.5), 0.09, 0.03 + 0.025*sin(p))
        Foliage.spray(k.g, at.x,at.y,at.z, reach,0.19 + 0.04*sin(p*1.7), p, plan.leaves, 2 + i%3, near and 8 or 5)
    end
    for i = 1, near and plan.trails or 0 do
        local p = phase + i*3.7
        local at = k:at((width - 0.2) * ((i-0.5)/plan.trails - 0.5) + 0.05*sin(p), 0.055, 0.11)
        leaf(k.g, at.x,at.y,at.z, pi/2 + 0.8*sin(p*1.9) - k.yaw, 0.20 + 0.03*sin(p), -0.12,
            plan.greens[1 + (floor(phase) + i)%#plan.greens], 0.3)
    end
end

-- Plant a narrow window box whose earth lies at the origin of the frame and whose wall stands behind it at local -Z.
-- The place itself varies the planting, so no two windows match. A plan names the kind, the size and the colours of its
-- flowers, the reach of its leaves and the number of heads, sprays and trailing leaves.
return function(k, width, plan)
    local phase = 40 + 3.7*k.x + 2.3*k.y + 5.1*k.z
    k.g:plant(k.x, k.y, k.z, 0.34, 1.6)
    foliage(k, width, plan, phase)
    flowers(k, width, plan, phase)
    k.g:still()
end
