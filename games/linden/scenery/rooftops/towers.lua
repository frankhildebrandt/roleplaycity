-- What only high roofs carry: the crane for the window cleaners and red lamps for aircraft.
local M = require("games.linden.scenery.materials")
local Towers = {}
local iron,paint,zinc = M.iron+0x3b4246,M.lacquer+0xb9a24a,M.iron+0x8b9292

-- Its jib reaches over the edge, the cradle rests on the roof.
Towers.cradle = {w=3.2,d=6.6,draw=function(s)
    for side=-1,1,2 do s:box(side*0.9,0.08,0,0.14,0.16,6.4,iron) end
    s:box(0,1.05,-0.8,2.2,1.5,2.6,paint)
    s:box(0,2.3,-0.8,1,1.1,1,zinc)
    s:box(0,2.7,1.1,0.42,0.42,4.4,paint)
    if s.detail>1 then return end
    s:box(0,2.7,3.2,2.6,0.16,0.16,iron)
    s:box(0,0.75,2.4,2.9,0.9,0.7,zinc)
    for side=-1,1,2 do s:tube(side*1.2,1.2,2.9,side*1.2,2.66,3.2,0.02,0.02,4,iron) end
end}

Towers.beacon = {w=0.7,d=0.7,draw=function(s)
    s:box(0,0.9,0,0.14,1.8,0.14,iron)
    s:box(0,1.95,0,0.34,0.34,0.34,0x01ff3b22)
end}

return Towers
