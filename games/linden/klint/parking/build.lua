local Leaf = require("games.linden.doors.leaf")
local Decks = require("games.linden.klint.parking.decks")
local Sites = require("games.linden.klint.parking.sites")
local Build = {}
Build.__index = Build

function Build.new(site)
    return setmetatable({site=site,parts={},solids={},labels={},lamps={}},Build)
end

function Build:box(x,y,z,w,h,d,color)
    self.parts[#self.parts+1] = {x,y,z,w,h,d,color}
end

function Build:solid(u,y,v,w,h,d,step)
    local p = self.site
    local x,z = Sites.point(p,u,v)
    self.solids[#self.solids+1] = {
        x=x,y=p.y+y-h/2,z=z,w=w,h=h,d=d,volume=true,cos=p.c,sin=p.s,step=step,
    }
end

function Build:wall(x,y,z,w,h,d,color,step)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d,step)
end

function Build:sign(text,u,y,v,height,angle,color)
    local x,z = Sites.point(self.site,u,v)
    self.labels[#self.labels+1] = {text,x,self.site.y+y,z,height,self.site.yaw+math.rad(angle),color or 0xfff1cc,0.036}
end

function Build:light(u,y,v,radius,color,power)
    local x,z = Sites.point(self.site,u,v)
    self.lamps[#self.lamps+1] = {x,self.site.y+y,z,radius,color,power,true}
end

-- A cabin and its stacked neighbours have separate interaction triggers.
local function reachable(door,player)
    return (player.state.floor or 0)==door.floor and math.abs(player.x-door.x)<door.w/2+0.18
        and math.abs(player.z-door.z)<1.3
end

function Build:door(objects,u,v,id,level)
    local p = self.site
    local door = {x=p.x+u,y=p.y+(level or 0)*Decks.pitch,z=p.z+v,w=1.5,h=2.3,d=0.1,id=id,
        style=level and "lift" or "privacy",automatic=level~=nil,
        floor=level or 0,yaw=0,cos=1,sin=0,swing=0,depth=0,leaves={},reachable=reachable}
    local x,z = door.x+24,door.z+24
    for side=-1,1,2 do
        local box = Leaf.add(door,side)
        Leaf.pose(door.leaves[#door.leaves],0,box)
        objects.solids:add(box,x-2,z-1,x+2,z+1)
    end
    objects.klintDoors[#objects.klintDoors+1] = door
    objects.doors:add(door,x,z,x,z)
end

function Build:install(objects)
    local c,s = math.abs(self.site.c),math.abs(self.site.s)
    for _,b in ipairs(self.solids) do
        local rx,rz = (b.w*c+b.d*s)/2,(b.w*s+b.d*c)/2
        objects.solids:add(b,b.x+24-rx,b.z+24-rz,b.x+24+rx,b.z+24+rz)
    end
end

return Build
