local Site = require("games.linden.klint.tides.site")
local M = require("games.linden.scenery.materials")
-- A knee-high stone beside the walk tells guests on Breaker Street where to turn. It carries the only name of the venue.
local Stele = {x=690.5,y=0,z=12842.2,yaw=math.pi,w=1.5,h=0.62}
local stone,ink = M.concrete+0xd2cabb,0x1f3b45

function Stele.draw(k)
    k:box(0,Stele.h/2-0.15,0,Stele.w,Stele.h+0.3,0.22,stone)
end

function Stele.sign(fonts)
    local front = 0.114
    fonts.serif:sign(Site.name,Stele.x+front*math.sin(Stele.yaw),Stele.y+0.36,Stele.z+front*math.cos(Stele.yaw),0.24,
        Stele.yaw,ink,0.01)
end

return Stele
