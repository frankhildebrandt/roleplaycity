local report = require("games.linden.klint.lamp")
local Plan = {}
Plan.__index = Plan

function Plan.new(site,height)
    return setmetatable({site=site,h=height,parts={},solids={},doors={},lights={},props={}},Plan)
end

function Plan:box(x,y,z,w,h,d,color,angle)
    self.parts[#self.parts+1] = {x,y,z,w,h,d,color,angle}
end

-- A drawing function of its own receives a frame at this place, with local +Z turned by yaw.
function Plan:part(draw,x,y,z,yaw,data)
    self.parts[#self.parts+1] = {x,y,z,yaw,data,draw=draw}
end

function Plan:solid(x,y,z,w,h,d)
    self.solids[#self.solids+1] = {x=x,y=y-h/2,z=z,w=w,h=h,d=d}
end

function Plan:wall(x,y,z,w,h,d,color)
    self:box(x,y,z,w,h,d,color)
    self:solid(x,y,z,w,h,d)
end

function Plan:prop(id,x,z,angle,lift)
    local p = {id=id,x=x,z=z,yaw=angle,lift=lift}
    self.props[#self.props+1] = p
    return p
end

function Plan:light(x,y,z,range,power,color)
    self.lights[#self.lights+1] = {x,y,z,range,power,color or 0xffe6c6}
end

-- Sliding leaves disappear inside the flanking walls. A ninety degree turn faces the corridor.
function Plan:opening(x,z,span,width,style,color,side)
    local function section(u,y,w,h,tint)
        if side then self:wall(x,y,z+u,0.2,h,w,tint)
        else self:wall(x+u,y,z,w,h,0.2,tint) end
    end
    for dir=-1,1,2 do section(dir*(span+width)/4,self.h/2,(span-width)/2,self.h,color) end
    section(0,(self.h+2.36)/2,width,self.h-2.36,color)
    self.doors[#self.doors+1] = {x=x,z=z,w=width,style=style,side=side}
end

function Plan:draw(k)
    for _,p in ipairs(self.parts) do
        if p.draw then p.draw(k:at(unpack(p,1,4)),p[5]) else k:box(unpack(p)) end
    end
end

-- The street front alone, before a wall that stands for the lobby behind it.
function Plan:facade(k)
    local s = self.site
    local front = -s.d/2
    for _,p in ipairs(self.parts) do
        if p[3]<front+0.6 and p[3]-p[6]/2<front+0.3 then k:box(unpack(p)) end
    end
    k:box(0,self.h/2,front+0.7,s.w-0.2,self.h,0.1,0x6f665a)
    k:box(0,self.h+0.09,0,s.w,0.18,s.d,s.tint)
end

-- The lamp on the threshold lights the pavement as well, so it counts as a street lamp.
function Plan:illuminate(renderer,y)
    local s = self.site
    for _,l in ipairs(self.lights) do
        report(renderer,s.x+l[1],y+l[2],s.z+l[3],l[4],l[6],l[5],l[3]<=-s.d/2,1.6)
    end
end

return Plan
