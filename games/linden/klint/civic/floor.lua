local Sliding = require("games.linden.klint.sliding")
local Sites = require("games.linden.klint.civic.sites")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Floor = {install=require("games.linden.klint.kcpd.build").install}
Floor.__index = Floor

-- Keep world coordinates for the shared object index and local coordinates for the street mesh.
function Floor.new(site,n)
    return setmetatable({site=site,floor=n,y=site.y+n*Sites.pitch,finish=site.finish,
        parts={},solids={},doors={},props={},labels={},lights={}},Floor)
end

function Floor:box(...)
    self.parts[#self.parts+1] = {...}
end

-- A drawing function of its own receives a frame at this place, with local +Z turned by yaw.
function Floor:part(draw,x,y,z,yaw,data)
    self.parts[#self.parts+1] = {x,y,z,yaw,data,draw=draw}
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

-- Only the lamps before both entrances count as street lamps. A house with many lamps names a shorter reach for them.
function Floor:light(x,y,z,range,tint,power)
    self.lights[#self.lights+1] = {self.site.x+x,self.y+y,self.site.z+z,range,tint,power,math.abs(z)>self.site.d/2,self.site.reach or 1.7}
end

function Floor:door(x,z,width,degrees,style)
    local d = Sliding.new({id=self.site.id+self.floor*100+#self.doors+1,floor=self.floor,
        x=self.site.x+x,y=self.y+0.012,z=self.site.z+z,w=width,h=2.45,yaw=math.rad(degrees),
        style=style,automatic=style=="entry"})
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
