local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Rooms = require("games.linden.klint.window_rooms")
local curtain = require("games.linden.klint.houses.front.curtain")
local Bays = {}
local iron,bronze,steel = M.iron+0x34393a,M.iron+0x7d6742,M.iron+0x6b6f6d
local stone,block,joint = M.exterior(M.concrete)+0x877b6b,M.lacquer+0x8fa39b,M.concrete+0x6f7570
local shadow = M.iron+0x1c2021

-- Lintel and sill survive whatever has been built into the opening. From further away the sill goes, as it does below
-- the windows next to it.
local function opening(k,x,z,w,trim)
    if k.detail>1 then return end
    if k.detail==1 then return k:panel(x,2.98,z+0.08,w+0.28,0.2,trim) end
    k:box(x,2.98,z-0.02,w+0.28,0.2,0.2,trim)
    k:box(x,0.83,z,w+0.24,0.15,0.34,trim)
end

-- Glass blocks for a workshop that wants light and no thieves. A small vent sits in the upper corner.
function Bays.glassblock(k,x,z,w,u,trim)
    opening(k,x,z,w,trim)
    k:panel(x,1.9,z-0.04,w,1.98,block)
    if k.detail>1 then return end
    k:panel(x+w*(u.seed%2-0.5)*0.5,2.58,z-0.01,w*0.32,0.46,shadow)
    if k.detail>0 then return end
    local columns = math.floor(w/0.3)
    for i=1,columns-1 do k:panel(x-w/2+i*w/columns,1.9,z-0.025,0.022,1.98,joint) end
    for i=1,6 do k:panel(x,0.91+i*1.98/7,z-0.024,w,0.022,joint) end
end

-- Bricks of another batch, sometimes painted together with the wall in front of them.
function Bays.bricked(k,x,z,w,u,trim)
    opening(k,x,z,w,trim)
    k:panel(x,1.9,z-0.07,w,1.98,Masonry.infill+(u.seed%3)*0x0b0806)
    if k.detail>0 or u.seed%2==0 then return end
    k:box(x,2.4,z-0.03,0.52,0.36,0.1,steel)
    for i=-2,2 do k:panel(x,2.4+i*0.065,z+0.022,0.44,0.03,shadow) end
end

function Bays.louvre(k,x,z,w,u,trim)
    opening(k,x,z,w,trim)
    k:panel(x,1.9,z-0.05,w,1.98,shadow)
    local count = k.detail==0 and 11 or k.detail==1 and 5 or 2
    for i=1,count do
        local y,h = 0.92+(i-0.5)*1.96/count,1.96/count
        k:panel(x,y,z-0.03+(k.detail==0 and 0.02 or 0),w-0.1,h*0.62,u.paint)
    end
    if k.detail>1 then return end
    for s=-1,1,2 do k:panel(x+s*(w/2-0.04),1.9,z,0.08,1.98,u.paint) end
end

function Bays.curtain(k,x,z,w,u)
    curtain(k,u,x,z-0.02,0,3.2,w,0)
    if k.detail>1 then return end
    k:box(x,3.28,z-0.02,w+0.3,0.16,0.3,iron)
    for s=-1,1,2 do k:panel(x+s*(w/2+0.07),1.6,z+0.01,0.14,3.2,iron) end
end

-- A tower takes its deliveries through a wide gate in the side street.
Bays.dock = Bays.curtain

-- A flush steel door without a handle outside, its vent, and a lamp cage.
function Bays.service(k,x,z,w,u)
    local door = x+(u.seed%2-0.5)*(w-1.3)*0.8
    k:panel(door,1.2,z+0.01,1.24,2.4,iron)
    k:panel(door,1.14,z+0.025,1.04,2.18,u.paint)
    if k.detail>1 then return end
    k:box(door,2.5,z,1.44,0.14,0.26,iron)
    k:panel(door,0.2,z+0.035,1,0.3,steel)
    if k.detail>0 then return end
    for i=0,4 do k:panel(door,1.72+i*0.07,z+0.035,0.6,0.035,shadow) end
    k:box(door,2.78,z+0.05,0.2,0.26,0.16,iron)
    k:box(door+0.44,1.05,z+0.04,0.05,0.18,0.03,steel)
end

-- A tall pane on a low stone base between the piers of a grand house.
function Bays.tall(k,x,z,w,u)
    k:panel(x,1.66,z,w,2.9,bronze)
    k:panel(x,1.78,z+0.03,w-0.14,2.5,Rooms.tint(u.rooms,u.key))
    if k.detail>1 then return end
    k:panel(x,0.34,z+0.05,w,0.44,stone)
    k:panel(x,2.5,z+0.06,w-0.1,0.07,bronze)
    k:panel(x+(u.seed%2-0.5)*w*0.34,1.78,z+0.055,0.06,2.5,bronze)
end

return Bays
