local Foliage = require("games.linden.scenery.nature.foliage")
local Geranium = require("games.linden.scenery.planter.geranium")
local leaf = require("games.linden.scenery.planter.leaf")
local sin = math.sin
local leavesPerSpray = {[0] = 8, 6}

-- Low leaves hide most of the earth. The mask frays their corners, so it still shows between the plants.
local function cover(k, u, side, reach, color)
    local x, z = u + 0.5*side*reach, 0.33
    k:tri(u-reach,0.05,z, u+reach,0.03,z, x,0.13,-z*0.4, color)
    k:tri(u+reach,0.05,-z, u-reach,0.03,-z, x-side*reach,0.12,z*0.4, color)
end

-- One head rises from the earth between its leaves. Young heads share their place with a broad single leaf.
local function clump(k, u, side, height, phase, young, colors, greens)
    local g, a = k.g, side * (1.15 + 0.5*sin(phase*1.9)) - k.yaw
    local foot = k:at(u, -0.035, side*0.03)
    local head = k:at(u + 0.07*sin(phase*4), height, side*0.14)
    Geranium.head(g, foot, head.x,head.y,head.z, a, 0.082 + 0.006*sin(phase), young, colors)
    if not young then return end
    local at = k:at(u, 0.20, side*0.12)
    leaf(g, at.x,at.y,at.z, a + 1.1, 0.27, 0.15, greens[1 + math.floor(phase)%3], 0.36)
end

-- Plant geraniums in a box whose earth lies at the origin of the frame. They lean over both long edges in turn.
-- The shared root opens the gaps between the leaves and lets the plants sway. Leaves need five tones, greens three.
-- A bed may bring its own varieties of flowers.
return function(k, width, count, seed, leaves, greens, varieties)
    local g = k.g
    varieties = varieties or Geranium.varieties
    g:plant(k.x, k.y, k.z, 0.44, 2)
    for i = 1, count do
        local phase, side = seed + i*1.3, (seed + i) % 2 == 0 and 1 or -1
        local young = math.floor((seed + i) / 2) % 2 == 1
        local u = (width - 0.34) * ((i - 0.5) / count - 0.5) + 0.05*sin(phase*1.7)
        local height = 0.34 + 0.05*sin(phase*2.6)
        local colors = varieties[(seed + (i % 3 == 0 and 1 or 0)) % #varieties + 1]
        local bush = k:at(u, 0.08, side*0.02)
        Foliage.spray(g, bush.x,bush.y,bush.z, 0.43,height*0.90, phase, leaves, 2 + (seed+i)%3,
            leavesPerSpray[k.detail] or 4)
        if k.detail < 2 then cover(k, u, side, 0.58*width/count, leaves[2 + (seed+i)%2]) end
        if k.detail == 0 then
            clump(k, u, side, height, phase, young, colors, greens)
        else
            local head = k:at(u, height - 0.05, side*0.14)
            Geranium.far(g, head.x,head.y,head.z, side*1.15 - k.yaw, 0.08, k.detail == 1 and 2 or 1, colors)
        end
    end
    g:still()
end
