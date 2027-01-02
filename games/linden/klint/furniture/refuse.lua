local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Yard = require("games.linden.scenery.traces.models.yard")
local Trash = require("games.linden.scenery.traces.models.wrappers")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Bulk = require("games.linden.scenery.traces.models.bulk")
local sack = require("games.linden.klint.furniture.sack")
local black, clear = {0x1c1e1f,0x232626,0x191b1d}, 0x74848a
local stain = {1,0.7,1.2,0.85,1.1,0.64,1.25,0.9}

-- Position, half width, height and the clear recycling bags of a heap. Bags lean on the row behind.
local heap = {
    {-0.86,0,-0.1,0.37,0.62}, {-0.19,0,-0.14,0.39,0.68}, {0.5,0,-0.1,0.36,0.6,true},
    {-0.52,0,0.24,0.33,0.5}, {0.17,0,0.25,0.31,0.47,true}, {0.18,0.42,-0.08,0.31,0.48},
}

-- Put out at the kerb on the evening before collection.
local function sacks(k,item)
    local turn = item.seed%3
    for i,p in ipairs(heap) do
        local x,y,z,r,h,recycling = unpack(p)
        if i<5+turn then sack(k,x,y,z,r,h,recycling and clear or black[(i+turn)%3+1],item.seed+i*2.3) end
    end
    Yard.kartonbund(k:at(0.97,0,0.06,82+turn*5))
    if k.detail>0 then return end
    Paint.spot(k,-0.2,0.003,0.3,0.92,0.3,M.flags+0x4f4a41,stain)
    Yard.kartonbund(k:at(0.97,0.153,0.04,91-turn*4))
    Trash.wickelpapier(k:at(-1.07,0.006,0.37,turn*40))
end

local function pallets(k,item)
    local n = 2+item.seed%3
    for i = 0,n-1 do Cargo.holzpalette(k:at(0,i*0.146,0,(item.seed+i*5)%9-4)) end
    if k.detail>0 then return end
    Trash.folienrest(k:at(0.31,n*0.146+0.01,0.1,24))
end

local left = {Bulk.sessel,Bulk.waschmaschine,Bulk.stuhlbruch,Bulk.roehrenfernseher,Bulk.schublade}

-- Broken furniture and packaging wait beside the back doors.
local function clearance(k,item)
    left[item.seed%#left+1](k:at(-0.62,0,0,item.seed%31-15))
    local crate = k:at(0.36,0,0,item.seed%13-6)
    Cargo.bruchkiste(crate)
    if k.detail>0 then return end
    Yard.kartonbund(crate:at(0,0.05,0))
end

return {
    sacks = {2.5,0.84,0.92,brittle=25,draw=sacks},
    pallets = {1.2,0.9,0.72,brittle=45,draw=pallets},
    clearance = {2.1,0.9,1,brittle=45,draw=clearance},
}
