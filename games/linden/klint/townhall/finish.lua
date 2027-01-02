-- Oak floors, a stone hall and plaster ceilings with a plain cornice.
local M = require("games.linden.scenery.materials")
local Stairs = require("games.linden.klint.civic.stairs")
local Site = require("games.linden.klint.townhall.site")
local oak,tile = M.planks+0x8a6242,0x9fb3ab
local y = 4.23
-- Tiled areas of each floor: left, right, back and front.
local halls = {[0]={{-11,3.2,1.95,9.23},{-2.7,3.2,-9.23,1.95},{-11,-8.9,-9.23,1.95}},{{-8.8,-2.8,1.95,4.5}}}
local wet = {[0]={-8.5,-2.8,-9.23,-4.7},{-8.5,-2.8,-9.23,-4.7}}

local function sheet(b,r,height,color)
    b:box((r[1]+r[2])/2,height,(r[3]+r[4])/2,r[2]-r[1],0.002,r[4]-r[3],color)
end

local function joints(b,r)
    for i=math.ceil(r[1]),math.floor(r[2]) do b:box(i,0.006,(r[3]+r[4])/2,0.012,0.002,r[4]-r[3],b.finish.joint) end
    for i=math.ceil(r[3]),math.floor(r[4]) do b:box((r[1]+r[2])/2,0.006,i,r[2]-r[1],0.002,0.012,b.finish.joint) end
end

local function fields(b,open,visit)
    if open then return Stairs.bays(b.site,visit,0.06) end
    visit(-Site.w/2+0.3,Site.w/2-0.3,-Site.d/2+0.3,Site.d/2-0.3)
end

return function(b)
    fields(b,b.floor>0,function(x1,x2,z1,z2) sheet(b,{x1,x2,z1,z2},0.002,oak) end)
    for _,r in ipairs(halls[b.floor]) do
        sheet(b,r,0.004,b.finish.floor)
        joints(b,r)
    end
    sheet(b,wet[b.floor],0.005,tile)
    fields(b,b.floor==0,function(x1,x2,z1,z2)
        b:box((x1+x2)/2,y+0.01,(z1+z2)/2,x2-x1,0.02,z2-z1,b.finish.ceiling)
    end)
    for s=-1,1,2 do
        b:box(0,y-0.08,s*(Site.d/2-0.36),Site.w-0.6,0.16,0.14,b.finish.ceiling)
        b:box(s*(Site.w/2-0.36),y-0.08,0,0.14,0.16,Site.d-0.8,b.finish.ceiling)
    end
end
