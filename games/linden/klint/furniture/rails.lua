local M = require("games.linden.scenery.materials")
local Cycles = require("games.linden.scenery.city.cycles")
local Paint = require("games.linden.scenery.traces.paint")
local Foliage = require("games.linden.scenery.nature.foliage")
local row = require("games.linden.scenery.planter.row")
local iron, zinc = M.iron+0x343936, M.iron+0x86867a
local leaves = M.palette(M.leaves,{0x2d3f2e,0x3a4d36,0x4b5b3c,0x646f42,0x7f8752})
local greens = {0x4b5b3c,0x5d6b40,0x737d4b}
local blooms = {{0xdcbd8a,0xceac77,0xb09262},{0xa94a38,0x943c2c,0x7f3528},{0xb07f7a,0x986c68,0x805a57},{0xc48657,0xae7247,0x935f3c}}

-- The two bicycles lean against opposite faces of the street rail.
local function locks(k,item)
    for s = -1,1,2 do
        local x = 1.03*s
        k:cord(0.062,iron,{x-0.58,0,0,x-0.58,0.84,0,x-0.46,0.988,0,
                            x+0.46,0.988,0,x+0.58,0.84,0,x+0.58,0,0})
        k:box(x,0.617,0,1.14,0.104,0.074,iron)
        Cycles.single(k:at(x,0,s*0.153,s>0 and 0 or 180),{seed=item.seed+s})
        if k.detail == 0 then
            local lock = k:at(x-s*0.174,0,s*0.082,90)
            lock:loop(0,0.62,0,0.143,0.18,0.019,0xb6873b,true,8)
            lock:box(0,0.461,0,0.212,0.052,0.091,iron)
            for t = -1,1,2 do
                k:post(x+t*0.58,0,0,0.122,0.043,zinc)
                k:post(x+t*0.58,0.754,0,0.068,0.093,0xd3c394)
            end
        end
    end
end

-- A small standard tree shares one root in the soil with its stem.
local function standard(k,x,seed)
    local root = k:at(x,0.7,0)
    k.g:plant(root.x,root.y,root.z,1.7,0.8)
    k:post(x,0.66,0,0.035,0.9,M.bark+0x594336)
    if k.detail==0 then Foliage.tuft(k.g,root.x,root.y+0.93,root.z,0.33,0.6,seed,leaves,3,5,true) end
    Foliage.spray(k.g,root.x,root.y+0.93,root.z,0.38,0.74,seed,leaves,3,k.detail==0 and 32 or 28)
    k.g:still()
end

local function planter(k,item)
    local shell = item.seed%2==0 and M.iron+0x544235 or M.concrete+0x807967
    k:bevel(0,0.323,0,3.54,0.636,0.864,shell,0.048)
    k:bevel(0,0.635,0,3.61,0.111,0.934,iron,0.032)
    k:box(0,0.69,0,3.44,0.027,0.81,M.soil+0x3c3028)
    row(k:at(0,0.7035,0),3.4,6,item.seed,leaves,greens,blooms)
    for s = -1,1,2 do standard(k,1.36*s,item.seed+s*1.7) end
    if k.detail>0 then return end
    for i = -3,3 do
        for turn = 0,180,180 do Paint.face(k:at(0,0,0,turn),i*0.461,0.315,0.434,0.022,0.558,iron) end
    end
end

return {
    locks = {3.91,0.97,1.13,brittle=70,draw=locks},
    planter = {3.61,0.94,2.42,brittle=180,draw=planter},
}
