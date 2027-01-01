local Leaf = require("games.linden.doors.leaf")
local Sites = require("games.linden.klint.motors.sites")
local rooms = require("games.linden.placements.shop_rooms")
local Build = {}
Build.__index = Build

function Build.new(site)
    return setmetatable({site=site,parts={},solids={},doors={},props={},labels={},lights={}},Build)
end

-- Keep the drawing in local coordinates. Index the centre of each part in world space.
function Build:part(draw,x,z,...)
    local u,v = Sites.point(self.site,x,z)
    self.parts[#self.parts+1] = {x=u,z=v,draw=draw,args={x,z,...}}
end

local function box(k,x,z,y,w,h,d,color,detail)
    if k.detail<=detail then k:box(x,y,z,w,h,d,color) end
end

function Build:box(x,y,z,w,h,d,color,detail)
    self:part(box,x,z,y,w,h,d,color,detail or 3)
end

function Build:solid(x,y,z,w,h,d,angle)
    local u,v = Sites.point(self.site,x,z)
    local yaw = self.site.yaw+math.rad(angle or 0)
    local c,s = math.cos(yaw),math.sin(yaw)
    local rx,rz = (w*math.abs(c)+d*math.abs(s))/2,(d*math.abs(c)+w*math.abs(s))/2
    self.solids[#self.solids+1] = {x=u,z=v,y=y-h/2,w=w,h=h,d=d,volume=true,cos=c,sin=s,rx=rx,rz=rz}
end

function Build:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Build:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=x,z=z,yaw=yaw,lift=lift or 0.008}
end

function Build:light(x,y,z,r,color,power)
    local u,v = Sites.point(self.site,x,z)
    self.lights[#self.lights+1] = {x=u,y=y,z=v,r=r,color=color,power=power}
end

function Build:sign(text,x,y,z,size,color)
    local u,v = Sites.point(self.site,x,z)
    self.labels[#self.labels+1] = {text,u,y,v,size,self.site.yaw,color,0.036}
end

function Build:door(x,z,width,height,style)
    local u,v = Sites.point(self.site,x,z)
    self.doors[#self.doors+1] = {x=u,z=v,w=width,h=height,style=style}
end

local function reachable(d,p)
    local x,z = p.x-d.x,p.z-d.z
    return (p.state.floor or 0)==0 and math.abs(x*d.cos-z*d.sin)<d.w/2+0.18
        and math.abs(x*d.sin+z*d.cos)<1.3
end

-- The two moving leaves and their collision poses are private to each world.
function Build:install(objects)
    local p,half = self.site,objects.size/2
    local site = objects:group({x=p.x,z=p.z,yaw=p.turn})
    rooms(site,nil,-p.office,true)
    for _,item in ipairs(self.props) do site:place(item.id,item).fixed=true end
    for _,b in ipairs(self.solids) do
        local x,z = b.x+half,b.z+half
        objects.solids:add(b,x-b.rx,z-b.rz,x+b.rx,z+b.rz)
    end
    for i,a in ipairs(self.doors) do
        local d = {x=a.x,y=0.012,z=a.z,w=a.w,h=a.h,d=0.14,floor=0,id=p.id+i,
            yaw=p.yaw,cos=p.c,sin=p.s,style=a.style,swing=0,depth=0,
            automatic=true,leaves={},reachable=reachable}
        local x,z,r = a.x+half,a.z+half,a.w+0.25
        objects.klintDoors[#objects.klintDoors+1] = d
        objects.doors:add(d,x,z,x,z)
        for side=-1,1,2 do
            local leaf = Leaf.add(d,side)
            Leaf.pose(d.leaves[#d.leaves],0,leaf)
            objects.solids:add(leaf,x-r,z-r,x+r,z+r)
        end
    end
end

return Build
