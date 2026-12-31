local Stations = require("games.linden.island.stations")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Profile = require("games.linden.klint.lanes.profile")
local Forecourt = {}
local offset, half = 12.5, 4.5
local centre = 29
Forecourt.curb = {{Profile.corner,centre-offset-half},{centre-offset+half,centre+offset-half},{centre+offset+half,48}}

-- A grid plot faces the avenue 22 m south of the first pump.
function Forecourt.at(cell)
    for _,p in ipairs(Stations.klint) do
        if p.x==cell.x-5*cell.sx and p.z==cell.z+2 then return p end
    end
end

function Forecourt.paved(u,v)
    local x = math.abs(u-centre)
    if v>=Profile.wall then return x<=18 and v<=36 end
    return math.abs(x-offset)<half
end

local function drain(k,x)
    Paint.sheet(k,x,0.036,11.3,6.6,0.26,M.iron+0x444846)
    for i=-16,16 do
        Paint.sheet(k,x+i*0.194,0.039,11.3,0.121,0.185,0x212625)
    end
end

-- Two dropped driveways meet the street at the same height as the yard.
function Forecourt.draw(k,road)
    k:box(0,road-0.09,-1.5,36,0.18,25,M.asphalt+0x494b4a)
    local depth = Profile.wall-Profile.road
    for s=-1,1,2 do
        k:box(s*offset,road-0.09,11+depth/2,2*half,0.18,depth,M.asphalt+0x565652)
        if k.detail==0 then drain(k,s*offset) end
    end
    if k.detail>1 then return end
    Paint.sheet(k,0,0.035,-2.47,16.2,13.1,M.concrete+0x797b73)
    for s=-1,1,2 do
        Paint.sheet(k,0,0.038,-2.47+s*6.32,15.78,0.094,M.chalk+0xe2d6ad)
        if k.detail==0 then
            for i=-1,1,2 do
                local x = s*(offset+i*0.82)
                Paint.stroke(k,0.036,0.16,0x3c3e3d,{x,10.8,x,8,x-s*0.2,5.6,x-s*1.1,3.8,x-s*2.7,2.1})
            end
        end
    end
end

return Forecourt
