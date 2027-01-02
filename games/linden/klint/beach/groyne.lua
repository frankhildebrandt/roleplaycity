-- Rows of driven timbers hold the sand. They start buried in the beach and end under water.
local M = require("games.linden.scenery.materials")
local terrain = require("games.linden.klint.grounds")
local Groyne = {}
local dry, wet = M.planks+0x6f5f4c, M.planks+0x3d3b30
local step, sea = 0.62, -3

local function top(t,first)
    return first+0.75+(sea+0.55-first-0.75)*t
end

-- One body follows each run of six timbers, as deep as the lowest and as high as the first.
function Groyne.solids(site)
    local list = {}
    local first = terrain.height(site.x,site.z)
    local bearing = math.atan2(-site.v,site.u)
    for a = 0,site.length-0.1,6*step do
        local b = math.min(site.length,a+6*step)
        local m = (a+b)/2
        list[#list+1] = {x=site.x+m*site.u,y=-6,z=site.z+m*site.v,w=b-a,d=0.34,h=top(a/site.length,first)+6,
            cos=math.cos(bearing),sin=math.sin(bearing),volume=true}
    end
    return list
end

function Groyne.draw(k,site)
    local first = terrain.height(site.x,site.z)
    local stride = k.detail < 2 and 1 or 3
    for i = 0,math.floor(site.length/step),stride do
        local t = i*step
        local x,z = t*site.u,t*site.v
        local ground = terrain.height(site.x+x,site.z+z)
        local y = top(t/site.length,first)+(i*7)%5*0.06-0.2
        local color = y < sea+0.9 and wet or dry
        if stride == 1 then
            k:post(x,ground-0.5-site.y,z,0.16,y-ground+0.5,color,0.14+(i*3)%4*0.01,k.detail == 0 and 7 or 5)
        else
            local w,d = 3*step*math.abs(site.u)+0.22,3*step*math.abs(site.v)+0.22
            k:box(x+step*site.u,(ground+y)/2-site.y,z+step*site.v,w,y-ground,d,color)
        end
    end
    if k.detail > 1 then return end
    for s = -1,1,2 do
        local x,z,l = -s*0.2*site.v,s*0.2*site.u,site.length
        k:rod(x,first+0.35-site.y,z,x+l*site.u,sea+0.15-site.y,z+l*site.v,0.09,dry,4)
    end
end

return Groyne
