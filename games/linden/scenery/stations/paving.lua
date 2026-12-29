local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Paving = {}
local concrete, white = M.concrete+0x9b9f95, M.chalk+0xf5ebd2

local function wear(k)
    local edge = {0.64, 1, 0.63, 0.81, 0.94, 0.42, 0.66, 0.54, 1, 0.87}
    for _, spot in ipairs({{-1.82,1.14,0.26}, {-1.53,1.27,0.073}, {12.94,-0.36,0.558}, {12.66,0.11,0.138}}) do
        Paint.spot(k,spot[1],0.017,spot[2],spot[3],spot[3]*0.64,0x354341,edge)
    end
    for i = 1, 2 do
        local x = 10.83 + i*0.176
        Paint.stroke(k,0.018,0.105,0x485153,{x,1.97, x-0.034,3.54, x-0.176,4.27, x-0.69,5.75})
    end
    for i = -5, 5 do
        Paint.sheet(k,1.97+i*0.07,0.02,-4.58,0.037,0.42,0x242e31)
    end
    Paint.sheet(k,1.97,0.018,-4.58,0.807,0.513,0x657173)
    Paint.stroke(k,0.017,0.026,0x354240,{-2.19,-3.69,-1.69,-3.91,-1.1,-3.854,-0.87,-4.22,-0.12,-4.9})
end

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

function Paving.draw(k)
    if k.detail > 1 then return end
    Paint.sheet(k,5.514,0.012,0, 18.954,15.92,M.asphalt+0x646c6a)
    for i, kind in ipairs(Stations.lanes) do
        Paving.lane(k, (i-1)*Stations.spacing, M.chalk+B[kind])
    end
    if k.detail == 0 then wear(k) end
end

function Paving.island(k, p)
    k:box(0,0.07,0, p.w,p.h+0.02,p.d, concrete)
    if k.detail > 1 then return end
    for s = -1, 1, 2 do
        k:box(0,0.097,s*3.661, 1.21,0.117,0.09,B.fuel)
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
