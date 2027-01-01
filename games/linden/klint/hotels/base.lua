local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Sides = require("games.linden.klint.community.sides")
local stone = M.concrete+0xbba88d

-- The lobby floor shows windows to the side streets and to the yard, in the colours of the house.
return function(k,s)
    local b = {kind="block",style="finance",frontage={kind="hotel"},seed=s.index*131,facing=1}
    local site = {height=4.12,design={trim=M.iron+s.tint,stone=stone,shop=true}}
    for i=-1,1 do
        local along,out = i==0 and s.w or s.d,i==0 and s.d/2 or s.w/2
        local face = k:at(i*out,0,i==0 and out or 0,i*90)
        face.panel,face.b = Kit.panel,b
        if k.detail<2 then Paint.face(face,0,2.06,0.01,along,4.12,M.iron+s.tint) end
        Sides.wall(face,b,along,site,i)
    end
end
