local Sliding = require("games.linden.klint.sliding")
local Site = require("games.linden.klint.kcpd.site")
local Build = {}
Build.__index = Build
Build.mirror = require("games.linden.klint.kcpd.glass").add

-- Record one floor at a time. Detail meshes are divided at the same boundaries as the street tiles.
function Build.new(level)
    return setmetatable({floor=level,y=Site.heights[level],parts={},solids={},props={},doors={},labels={},lights={},lamps={}},Build)
end

function Build:box(x,y,z,w,h,d,color,yaw)
    self.parts[#self.parts+1] = {x,y+self.y,z,w,h,d,color,yaw}
end

-- A drawing function of its own receives a frame at this place, with local +Z turned by yaw.
function Build:part(draw,x,y,z,yaw,data)
    self.parts[#self.parts+1] = {x,y+self.y,z,yaw,data,draw=draw}
end

function Build:post(x,y,z,d,h,color,top,sides)
    self.parts[#self.parts+1] = {x,y+self.y,z,d/2,h,color,(top or d)/2,sides,kind="post"}
end

function Build:joint(x,y,z,w,d,darkness)
    self.parts[#self.parts+1] = {x,y+self.y,z,w,d,darkness,kind="joint"}
end

function Build:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=Site.x+x,y=y+self.y-h/2,z=Site.z+z,w=w,h=h,d=d,volume=true}
end

function Build:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Build:prop(id,x,z,yaw,lift)
    self.props[#self.props+1] = {id=id,x=Site.x+x,z=Site.z+z,yaw=yaw,y=self.y+(lift or 0)}
end

function Build:sign(text,x,y,z,height,yaw,color)
    self.labels[#self.labels+1] = {text,Site.x+x,self.y+y,Site.z+z,height,math.rad(yaw),color or 0xffebc3,0.036}
end

-- Lamps in the rooms burn around the clock. The basement has few of them, so each reaches farther.
function Build:light(x,y,z,range,tint,power)
    self.lights[#self.lights+1] = {Site.x+x,self.y+y,Site.z+z,range,tint,power,false,self.y<0 and 1.6 or nil}
end

-- Lamps in the open burn together with the street lighting.
function Build:lamp(x,y,z,range,tint,power)
    self.lamps[#self.lamps+1] = {Site.x+x,self.y+y,Site.z+z,range,tint,power}
end

function Build:door(x,z,width,degrees,style)
    local d = Sliding.new({x=Site.x+x,y=self.y+0.012,z=Site.z+z,w=width,h=style=="gate" and 3.15 or 2.45,
        floor=self.floor,yaw=math.rad(degrees),style=style,id=16000000+self.floor*100+#self.doors+1,
        automatic=style=="lift" or style=="entry" or style=="gate"})
    self.doors[#self.doors+1] = d
    return d
end

function Build:install(objects)
    local target = objects.floorLayers and objects.floorLayers[self.floor] or objects
    for _,p in ipairs(self.props) do
        local lift = p.y-target.height(p.x,p.z)
        target:place(p.id,{x=p.x,z=p.z,yaw=p.yaw,lift=lift}).fixed = true
    end
    for _,box in ipairs(self.solids) do
        local x,z = box.x+24,box.z+24
        objects.solids:add(box,x-box.w/2,z-box.d/2,x+box.w/2,z+box.d/2)
    end
    for _,d in ipairs(self.doors) do Sliding.install(objects,d) end
end

return Build
