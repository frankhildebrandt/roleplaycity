local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local wear = require("games.linden.scenery.stations.wear")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Paving = {}
local concrete, white = M.concrete+0x9b9f95, M.chalk+0xf5ebd2
local cap, depth = 3.661, 0.09

function Paving.lane(k, offset, accent)
    local x, z = Stations.halfWidth, Stations.halfLength
    for side = -1, 1, 2 do
        Paint.sheet(k,offset+x*side,0.021,0, 0.112,2*z,white)
        Paint.sheet(k,offset,0.022,z*side, 2*x+0.112,0.146,accent)
        Paint.sheet(k,offset,0.02,z*side*1.193, 4.68,1.346,accent)
        for i = -3, 3 do
            Paint.sheet(k,offset+i*0.579,0.024,z*side*1.193, 0.17,0.802,white,31)
        end
    end
end

function Paving.draw(k, site)
    if k.detail > 1 then return end
    Paint.sheet(k,5.514,0.012,0, 18.954,15.92,M.asphalt+0x646c6a)
    for i, kind in ipairs(Stations.lanes) do
        Paving.lane(k, (i-1)*Stations.spacing, M.chalk+B[kind])
    end
    if k.detail == 0 then wear(k, site, cap+depth/2) end
end

function Paving.island(k, p)
    k:box(0,0.07,0, p.w,p.h+0.02,p.d, concrete)
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        k:box(0,0.097,s*cap, 1.21,0.117,depth,B.fuel)
        k:box(s*0.591,0.086,0, 0.026,0.097,7.15,B.ink)
        for i = 0, 2 do
            k:box(s*0.603,0.09,s*(3.174-i*0.257), 0.012,0.107,0.135,B.fuel)
        end
        if k.detail == 0 then
            k:post(0,0.159,s*3.381,0.093,0.706,B.fuel,0.093,8)
            k:post(0,0.65,s*3.381,0.099,0.106,B.ink,0.099,8)
        end
    end
end

return Paving
