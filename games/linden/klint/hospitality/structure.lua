local Rooms = require("games.linden.klint.houses.rook_rooms")
local Sites = require("games.linden.klint.hospitality.sites")
local Leaf = require("games.linden.doors.leaf")
local Doors = require("games.linden.placements.haustueren")
local Structure = {}

-- Keep the office, lavatory and their hallway inside the original building envelope.
function Structure.walls(p,b)
    local center = (b.x-p.x)*p.c-(b.z-p.z)*p.s
    local boxes = {}
    local function solid(u,v,w,d,h,y)
        local x,z = Sites.point(p,u,v)
        boxes[#boxes+1] = {x=x,y=y or 0,z=z,w=w,d=d,h=h,cos=p.c,sin=p.s,volume=true,
            rx=(math.abs(p.c)*w+math.abs(p.s)*d)/2,rz=(math.abs(p.s)*w+math.abs(p.c)*d)/2}
    end
    solid(center,-(b.d+Rooms.back)/2,b.w,b.d-Rooms.back,b.h)
    solid(center,-Rooms.back/2,b.w,Rooms.back,b.h-3.75,3.75)
    for s=-1,1,2 do
        local width = b.w/2+s*center-7
        assert(width>0,p.name)
        solid(s*(7+width/2),-Rooms.back/2,width,Rooms.back,3.75)
        solid(s*4.05,0,5.9,0.22,3.75)
    end
    solid(0,0,2.2,0.24,1.08,2.67)
    Rooms.fit(solid)
    return boxes
end

-- Sliding leaves are indexed along their full travel, including on oblique waterfront lots. A tint darkens the panes.
function Structure.entrance(objects,p,depth,base,tint)
    local x,z = Sites.point(p,0,depth or 0.17)
    local d = {id=p.door,x=x,y=base or 0.018,z=z,w=2.2,h=2.65,d=0.14,floor=0,
        yaw=p.yaw,cos=p.c,sin=p.s,swing=0,depth=0,style="entry",automatic=true,tint=tint,
        leaves={},reachable=Doors.reachable}
    objects.klintDoors[#objects.klintDoors+1] = d
    x,z = x+objects.size/2,z+objects.size/2
    objects.doors:add(d,x,z,x,z)
    for side=-1,1,2 do
        local box = Leaf.add(d,side)
        Leaf.pose(d.leaves[#d.leaves],0,box)
        objects.solids:add(box,x-2.4,z-2.4,x+2.4,z+2.4)
    end
end

return Structure
