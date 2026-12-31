local Materials = require("games.linden.scenery.materials")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Foliage = require("games.linden.scenery.nature.foliage")
local Crate = require("games.linden.scenery.planter.crate")
local row = require("games.linden.scenery.planter.row")
local shrub = require("games.linden.scenery.planter.shrub")
local C = require("games.linden.scenery.traces.palette")
local Garden = {}
local tones = Materials.palette(Materials.leaves, {0x3a5435, 0x4c7039, 0x698744, 0x859e53, 0x99ac61})
local greens = {0x52773d, 0x6b8c47, 0x7f9c52}

-- The body of a street box and the rolled rim around its earth: width, depth, chamfer and height.
local body = {{2.16, 0.77, 0.038, -0.157}, {2.16, 0.77, 0.038, 0.46}}
local rim = {body[2], {2.21, 0.82, 0.045, 0.473}, {2.21, 0.82, 0.045, 0.505}, {2.05, 0.66, 0.02, 0.523}}

-- Rusting iron with geraniums that lean over both long edges.
function Garden.box(k, item)
    local metal = Materials.iron + (item.seed%3 == 0 and 0x496b62 or 0x92513b)
    if k.detail > 1 then
        k:box(0,0.174,0, 2.16,0.662,0.77,metal)
        Crate.bed(k, 2.06, 0.67, 0.523, C.earth)
    else
        Crate.wall(k, body[1], body[2], metal)
        if k.detail == 0 then
            for i = 2, #rim do Crate.wall(k, rim[i-1], rim[i], 0x604739) end
        else
            k:box(0,0.49,0, 2.21,0.065,0.82,0x604739)
        end
        Crate.earth(k, 2.06, 0.67, 0.523, C.earth)
    end
    row(k:at(0,0.523,0), 2.16, 4, item.seed, tones, greens)
end

-- A low garden boundary. Clipped shrubs spill through the painted rails.
function Garden.hedge(k, item)
    local rail = 0x325146
    k:bevel(0,0.029,0, 4.3,0.282,1.06,C.stone,0.056)
    if k.detail < 2 then
        k:box(0,0.144,0, 4.064,0.092,0.812,C.earth)
        for s = -1, 1, 2 do
            k:box(0,0.442,s*0.489, 4.137,0.062,0.053,rail)
            for i = -1, 1 do k:box(i*2.045,0.308,s*0.486, 0.073,0.548,0.073,rail) end
        end
    end
    for i = -2, 2 do
        local seed = item.seed+i
        local x, z = k.x+i*0.803*k.c, k.z-i*0.803*k.s
        local near = k.detail == 0
        shrub(k.g, x,k.y+0.19,z, 0.727,0.848+(seed%5)*0.088, seed, tones, near and 8 or 6, near and 22 or nil)
    end
end

-- Courtyard limes grow out of clinker beds capped with a shallow stone coping.
function Garden.lime(k, item)
    k:bevel(0,0.146,0, 2.19,0.538,2.19,Materials.brick+0x90503d,0.044)
    if k.detail < 2 then
        k:bevel(0,0.424,0, 2.26,0.091,2.26,C.stone,0.037)
        k:box(0,0.462,0, 1.91,0.049,1.91,C.earth)
    end
    local tree = {
        h = 7.6 + item.seed%7*0.21, yaw = item.seed*1.83,
        variant = Species.lime.first + item.seed%Species.lime.count,
    }
    Trees.broadleaf(k.g, k.x,k.y+0.41,k.z, tree, k.detail)
    if k.detail ~= 0 then return end
    for i = 0, 7 do
        local a = i*math.pi/4
        local x, z = k.x+math.cos(a)*0.72, k.z+math.sin(a)*0.72
        k.g:plant(x, k.y+0.486, z, 0.34, 1.5)
        Foliage.spray(k.g, x,k.y+0.533,z, 0.4,0.29, i+item.seed, tones, 3, 14)
        k.g:still()
    end
end

return Garden
