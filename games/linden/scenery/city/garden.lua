local Materials = require("games.linden.scenery.materials")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Foliage = require("games.linden.scenery.nature.foliage")
local C = require("games.linden.scenery.traces.palette")
local Garden = {}
local tones = Materials.palette(Materials.leaves, {0x3a5435, 0x4c7039, 0x698744, 0x859e53, 0x99ac61})
local flowers = {0xd35246, 0xf6ad32, 0xffe6bc, 0xbd738e}

-- A rusted rim, irregular runoff marks and clustered flowers spilling over the long edges.
function Garden.box(k, item)
    local metal = item.seed%3 == 0 and 0x496b62 or 0x92513b
    k:bevel(0,0.174,0, 2.16,0.662,0.77,metal,0.038)
    if k.detail < 2 then
        k:bevel(0,0.49,0, 2.21,0.065,0.82,0x604739,0.023)
        k:box(0,0.52,0, 2.08,0.044,0.7,C.earth)
    end
    for i = -2, 2 do
        local x = k.x + i*0.41*k.c
        local z = k.z - i*0.41*k.s
        local seed = item.seed+i
        Foliage.spray(k.g, x,k.y+0.69,z, 0.44,0.36,seed,tones,3,k.detail == 0 and 18 or 6)
        if k.detail == 0 then
            local h = 0.77 + 0.078*(seed%3)
            for s = -1, 1, 2 do
                local u = i*0.42 + s*0.101
                k:oval(u,h,s*0.215, 0.103,0.077,0.088,5,flowers[seed%4+1])
                k:oval(u,h+0.042,s*0.28, 0.037,0.037,0.028,4,C.yellow)
                k:tri(u-0.03,0.46,s*0.388, u,0.16+seed%5*0.051,s*0.388, u+0.035,0.46,s*0.388,0x624337)
            end
        end
    end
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
        local h = 0.519+(seed%5)*0.044
        Foliage.tuft(k.g, x,k.y+h,z, 0.727,h,seed,tones,3,k.detail == 0 and 8 or 6,k.detail == 0)
        if k.detail == 0 then Foliage.spray(k.g, x,k.y+h,z, 0.798,h*1.14,seed,tones,3,22) end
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
        Foliage.spray(k.g, k.x+math.cos(a)*0.72,k.y+0.533,k.z+math.sin(a)*0.72, 0.4,0.29,i,tones,3,14)
    end
end

return Garden
