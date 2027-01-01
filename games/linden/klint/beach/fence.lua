-- Chestnut paling on wire catches the drifting sand in front of the dune.
local M = require("games.linden.scenery.materials")
local terrain = require("games.linden.klint.grounds")
local Fence = {}
local slat, post, wire = M.planks+0x8c765a, M.planks+0x6b5842, M.iron+0x6a5646
local bay = 2.5

local function foot(site,t)
    return site.u*t,terrain.height(site.x+site.u*t,site.z+site.v*t)-site.y,site.v*t
end

function Fence.solids(site)
    local list = {}
    local bearing = math.atan2(-site.v,site.u)
    for t = bay/2,site.length,bay do
        local x,y,z = foot(site,t)
        list[#list+1] = {x=site.x+x,y=site.y+y-0.4,z=site.z+z,w=bay,d=0.14,h=1.5,
            cos=math.cos(bearing),sin=math.sin(bearing),volume=true}
    end
    return list
end

function Fence.draw(k,site)
    local lean = 0.1
    for t = 0,site.length+0.01,bay do
        local x,y,z = foot(site,t)
        k:rod(x,y-0.3,z,x-site.v*lean,y+1.25,z+site.u*lean,0.045,post,5)
        if t > 0 then
            local a,b,c = foot(site,t-bay)
            for _,h in ipairs({0.3,0.95}) do
                k:rod(a-site.v*lean*h,b+h,c+site.u*lean*h,x-site.v*lean*h,y+h,z+site.u*lean*h,0.012,wire,3)
            end
        end
    end
    if k.detail > 2 then return end
    local gap = k.detail == 0 and 0.16 or 0.32
    for i = 1,math.floor(site.length/gap) do
        local x,y,z = foot(site,i*gap)
        local sway,h = (i*5)%7*0.02-0.06,1.05+(i*3)%5*0.035
        k:rod(x,y-0.1,z,x+site.u*sway-site.v*lean,y+h,z+site.v*sway+site.u*lean,k.detail == 0 and 0.022 or 0.034,slat,3)
    end
end

return Fence
