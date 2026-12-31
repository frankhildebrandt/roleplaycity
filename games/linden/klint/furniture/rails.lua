local M = require("games.linden.scenery.materials")
local Cycles = require("games.linden.scenery.city.cycles")
local Paint = require("games.linden.scenery.traces.paint")
local iron, zinc = M.iron+0x343936, M.iron+0x86867a
local leaves = M.palette(M.leaves,{0x45513b,0x646a40,0x354a35})
local blooms = {0xceac77,0x943c2c,0x986c68,0xae7247}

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

local function planter(k,item)
    local shell = item.seed%2==0 and M.iron+0x544235 or M.concrete+0x807967
    k:bevel(0,0.323,0,3.54,0.636,0.864,shell,0.048)
    k:bevel(0,0.635,0,3.61,0.111,0.934,iron,0.032)
    k:box(0,0.69,0,3.44,0.027,0.81,M.soil+0x3c3028)
    for i = -3,3 do
        local seed = item.seed+i
        local x,h = i*0.461,0.93+(seed%4)*0.065
        k:oval(x,h-0.1,0,0.335,h-0.627,0.377,6,leaves[seed%3+1])
        if k.detail == 0 then
            for s = -1,1,2 do
                k:oval(x+s*0.093,h+0.115,s*0.244,0.16,0.122,0.149,5,leaves[(seed+s)%3+1])
                k:oval(x+s*0.098,h+0.204,s*0.29,0.093,0.081,0.098,4,blooms[seed%4+1])
                k:oval(x+s*0.17,h+0.154,s*0.327,0.084,0.069,0.054,4,blooms[(seed+1)%4+1])
                Paint.face(k:at(0,0,0,s>0 and 0 or 180),x,0.315,0.434,0.022,0.558,iron)
            end
        end
    end
    for s = -1,1,2 do
        local x = 1.36*s
        k:post(x,0.695,0,0.035,0.84,M.bark+0x594336)
        k:oval(x,1.627,0,0.368,0.641,0.399,7,leaves[(item.seed+s)%3+1])
        if k.detail == 0 then k:oval(x+0.049,2.088,0,0.251,0.328,0.271,6,leaves[1]) end
    end
end

return {
    locks = {3.91,0.97,1.13,brittle=70,draw=locks},
    planter = {3.61,0.94,2.42,brittle=180,draw=planter},
}
