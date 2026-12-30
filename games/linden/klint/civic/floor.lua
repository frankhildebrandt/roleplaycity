local Leaf = require("games.linden.doors.leaf")
local Sites = require("games.linden.klint.civic.sites")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Floor = {install=require("games.linden.klint.kcpd.build").install}
Floor.__index = Floor

-- Keep world coordinates for the shared object index and local coordinates for the street mesh.
function Floor.new(site,n)
    return setmetatable({site=site,floor=n,y=site.y+n*Sites.pitch,
        parts={},solids={},doors={},props={},labels={},lights={}},Floor)
end

function Floor:box(...)
    self.parts[#self.parts+1] = {...}
end

function Floor:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=self.site.x+x,y=self.y+y-h/2,z=self.site.z+z,w=w,h=h,d=d,volume=true}
end

function Floor:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Floor:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=self.site.x+x,z=self.site.z+z,yaw=yaw or 0,y=self.y+(lift or 0)}
end

function Floor:sign(text,x,y,z,height,yaw,color)
    self.labels[#self.labels+1] = {text,self.site.x+x,self.y+y,self.site.z+z,height,math.rad(yaw),color or 0xffedc4,0.036}
end

function Floor:light(x,y,z,range,tint,power)
    self.lights[#self.lights+1] = {self.site.x+x,self.y+y,self.site.z+z,range,tint,power,true}
end

local function reachable(d,p)
    local x,z = p.x-d.x,p.z-d.z
    return (p.state.floor or 0)==d.floor and math.abs(x*d.cos-z*d.sin)<d.w/2+0.18
        and math.abs(x*d.sin+z*d.cos)<1.3
end

function Floor:door(x,z,width,degrees,style)
    local yaw = math.rad(degrees)
    local d = {id=self.site.id+self.floor*100+#self.doors+1,floor=self.floor,
        x=self.site.x+x,y=self.y+0.012,z=self.site.z+z,w=width,h=2.45,d=0.14,
        yaw=yaw,cos=math.cos(yaw),sin=math.sin(yaw),style=style,leaves={},depth=0,
        swing=0,reachable=reachable,automatic=style=="entry"}
    for side=-1,1,2 do
        local box = Leaf.add(d,side)
        Leaf.pose(d.leaves[#d.leaves],0,box)
    end
    self.doors[#self.doors+1] = d
    return d
end

-- Officers open the passage for an escort. It closes when the last officer leaves.
function Floor:secure(door)
    door.teamOnly,door.custody = true,true
end

function Floor:across(z,left,right,at,name,style)
    if not at then return F.wall(self,(left+right)/2,z,right-left,0.2) end
    return F.partition(self,0,z,left,right,at,1.8,style or "oak",name)
end

function Floor:along(x,back,front,at,name,style)
    if not at then return F.wall(self,x,(back+front)/2,0.2,front-back) end
    return F.partition(self,x<0 and 1 or -1,x,back,front,at,1.6,style or "oak",name)
end

return Floor
