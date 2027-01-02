-- Goods that wait on the working quays. Each one knows its footprint, so drawing and collision agree.
local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Spills = require("games.linden.scenery.traces.models.spills")
local Harbour = require("games.linden.scenery.city.harbour")
local Freight = require("games.linden.klint.wharf.freight")
local Goods = {line=3.1}
local block, edge = M.concrete+0x85827a, M.concrete+0x6d6a62
local plate, worn = M.iron+0x6e4636, M.iron+0x53504b
local cable = M.wear+0x2b3134
local drums = M.palette(M.iron,{0x31566a,0x7f3b2c,0x586043})

-- Pallets that came back empty, with the oil for the deck machinery beside them.
local function pallets(k,seed)
    if k.detail > 0 then
        k:box(-0.72,0.42,0,1.15,0.84,0.64,C.wood)
    else
        for i = 0,4 do Cargo.holzpalette(k:at(-0.72+i%2*0.03,i*0.153,0,(seed+i*3)%5-2)) end
    end
    for i = 0,1 do
        local x,color = 0.38+i*0.68,drums[(seed+i)%3+1]
        k:post(x,0,i*0.1,0.29,0.88,color,0.29,k.detail == 0 and 14 or 7)
        if k.detail == 0 then
            for _,y in ipairs({0.02,0.29,0.57,0.85}) do k:post(x,y,i*0.1,0.302,0.025,color,0.302,14) end
            k:post(x+0.16,0.88,i*0.1,0.035,0.02,C.zinc,0.035,8)
        end
    end
    if k.detail == 0 then Spills.oelhaut(k:at(0.7,0.004,0.75)) end
end

-- A wooden reel rests against two wedges. Its cable leads off along the quay.
local function reel(k)
    local sides = k.detail == 0 and 18 or 9
    local r = 0.84
    for s = -1,1,2 do
        k:rod(0,r,s*0.44,0,r,s*0.5,r,C.wood,sides)
        if k.detail == 0 then
            k:rod(0,r,s*0.5,0,r,s*0.53,0.16,C.iron,10)
            for i = 0,2 do
                local a = i*math.pi/3
                local x,y = 0.74*math.cos(a),0.74*math.sin(a)
                k:rod(-x,r-y,s*0.51,x,r+y,s*0.51,0.028,C.oak,4)
            end
            k:box(s*0.72,0.07,0,0.3,0.14,0.9,C.oak)
        end
    end
    k:rod(0,r,-0.44,0,r,0.44,0.6,cable,sides)
    if k.detail == 0 then k:cord(0.032,cable,{0.3,0.34,0.2, 0.7,0.14,0.52, 1.1,0.034,0.7, 1.7,0.034,0.6, 2.4,0.034,0.82}) end
end

-- Cast blocks with a lifting eye, for weighing down whatever has to stay put.
local function blocks(k)
    for i,p in ipairs({{-0.8,0.38,0},{0.8,0.38,3},{-0.06,1.14,-4}}) do
        local b = k:at(p[1],p[2],0,p[3])
        b:bevel(0,0,0,1.5,0.74,0.74,block,0.035)
        if k.detail == 0 then
            b:box(0,-0.2,0.372,1.3,0.06,0.012,edge)
            b:loop(0.2*(i-2),0.37,0,0.07,0.09,0.014,C.rust,true,8)
        end
    end
end

-- Ship plates on timbers, slid out of line by the last lift.
local function plates(k,seed)
    for s = -1,1,2 do k:box(s*1.05,0.07,0,0.14,0.14,1.4,C.oak) end
    local n = k.detail == 0 and 6 or 1
    for i = 1,n do
        local h = k.detail == 0 and 0.03 or 0.2
        k:box((seed+i*5)%7*0.02-0.06,0.14+(i-0.5)*(h+(n > 1 and 0.004 or 0)),(i*3)%5*0.018-0.04,2.9,h,1.3,i%3 == 0 and worn or plate,(i*5)%4*0.5-0.8)
    end
    if k.detail > 0 then return end
    for s = -1,1,2 do k:box(s*0.9,0.36,0.1,0.07,0.05,0.16,C.zinc,12) end
end

local function crates(k,seed)
    Harbour.cargo(k,{kind=seed%2 == 0 and "ice" or "crates"})
end

for i,p in ipairs({
    {crates,2.05,0.8,1.15}, {reel,1.75,1.1,1.68}, {pallets,2.9,0.9,0.95},
    {Freight.catch,3.4,0.85,1.1}, {plates,3.05,1.5,0.38}, {blocks,3.15,0.85,1.5},
}) do
    Goods[i] = {draw=p[1],w=p[2],d=p[3],h=p[4]}
end

return Goods
