local Site = require("games.linden.klint.hospital.site")
local Sliding = require("games.linden.klint.sliding")
local Buckets = require("engine.world.buckets")
local Build = {}
Build.__index = Build

function Build.new(n)
    return setmetatable({floor=n,y=Site.base(n),parts={},solids={},labels={},lights={},props={},doors={},glass={},detail=1},Build)
end

function Build:box(x,y,z,w,h,d,color,angle)
    self.parts[#self.parts+1] = {x,self.y+y,z,w,h,d,color,angle,detail=self.detail}
end

function Build:rod(x,y,z,u,v,t,r,color,sides)
    self.parts[#self.parts+1] = {x,self.y+y,z,u,self.y+v,t,r,color,sides,rod=true,detail=self.detail}
end

-- A drawing function of its own receives a frame at this place, with local +Z turned by yaw.
function Build:part(draw,x,y,z,yaw,data)
    self.parts[#self.parts+1] = {x,self.y+y,z,yaw,data,draw=draw,detail=self.detail}
end

function Build:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=Site.x+x,y=self.y+y-h/2,z=Site.z+z,w=w,h=h,d=d,volume=true}
end

function Build:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Build:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=x,z=z,yaw=yaw,lift=lift}
end

function Build:sign(text,x,y,z,height,yaw,color)
    self.labels[#self.labels+1] = {text,Site.x+x,self.y+y,Site.z+z,height,math.rad(yaw),color or 0xfaffed,0.036}
end

-- Only the lamps before the entrance and above the ambulance bay count as street lamps.
function Build:light(x,y,z,r,color,power)
    self.lights[#self.lights+1] = {Site.x+x,self.y+y,Site.z+z,r,color,power,not Site.inside(Site.x+x,Site.z+z)}
end

function Build:door(x,z,width,degrees,style)
    self.doors[#self.doors+1] = {x=x,z=z,w=width,yaw=math.rad(degrees),style=style}
end

-- The animated leaves and their collision poses are private to each world.
function Build:install(objects)
    local n,half = self.floor,objects.size/2
    local layer = n==0 and objects or objects.floorLayers[n]
    if not layer then
        layer = setmetatable({floor=n,seats=Buckets.new(objects.size)},{__index=objects})
        objects.floorLayers[n] = layer
    end
    local base = setmetatable({height=function() return self.y end},{__index=layer})
    local group = base:group(Site)
    for _,p in ipairs(self.props) do group:place(p.id,p).fixed = true end
    for _,s in ipairs(self.solids) do
        local x,z = s.x+half,s.z+half
        objects.solids:add(s,x-s.w/2,z-s.d/2,x+s.w/2,z+s.d/2)
    end
    for i,p in ipairs(self.doors) do
        Sliding.install(objects,Sliding.new({x=Site.x+p.x,y=self.y+0.01,z=Site.z+p.z,w=p.w,h=2.45,floor=n,
            id=16100000+n*100+i,yaw=p.yaw,style=p.style,automatic=p.style~="privacy",
            access=p.style=="staff" and "clinic" or nil}))
    end
end

return Build
