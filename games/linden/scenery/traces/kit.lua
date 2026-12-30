local Frame = require("games.linden.scenery.coast.frame")
local Kit = {tri = Frame.tri, tube = Frame.tube, hem = Frame.hem, flag = Frame.flag, joint = Frame.joint}
Kit.__index = Kit
local Slope = setmetatable({}, Kit)
Slope.__index = Slope

-- All models share the coastal frame. Local +Z faces the viewer, Y starts at the support.
function Kit.new(g, cell, site)
    local k = Frame.new(g, cell, site, 0)
    if not site.roll then return setmetatable(k, Kit) end
    assert(site.yaw == 0)
    k.roll, k.c, k.s = site.roll, math.cos(site.roll), math.sin(site.roll)
    return setmetatable(k, Slope)
end

function Kit:box(x, y, z, w, h, d, color, angle)
    self.g:box(self.x + x*self.c + z*self.s, self.y + y, self.z + z*self.c - x*self.s,
               w, h, d, color, self.yaw + math.rad(angle or 0))
end

function Kit:rod(x, y, z, u, v, w, r, color, sides)
    self:tube(x,y,z, u,v,w, r,r,sides or 4,color)
end

function Kit:post(x, bottom, z, r, h, color, top, sides)
    self:tube(x,bottom,z, x,bottom+h,z, r,top or r,sides or (r < 0.1 and 6 or 8),color)
end

function Kit:ball(x, y, z, radius, color, height)
    self.g:oval(self.x + x*self.c + z*self.s, self.y + y, self.z + z*self.c - x*self.s,
                radius, height or radius, radius, 6, color)
end

-- Sweep an open or closed polyline. Shared corners keep bends connected.
function Kit:cord(r, color, points)
    for i = 1, #points-3, 3 do
        self:rod(points[i],points[i+1],points[i+2], points[i+3],points[i+4],points[i+5], r,color,3)
    end
end

function Kit:loop(x, y, z, rx, ry, r, color, upright, segments)
    segments = segments or 8
    local u, v, w = x+rx, y, z
    for i = 1, segments do
        local a = i * 2*math.pi / segments
        local dx, dy = rx*math.cos(a), ry*math.sin(a)
        local tx, ty, tz = x+dx, y+(upright and dy or 0), z+(upright and 0 or dy)
        self:rod(u,v,w, tx,ty,tz, r,color,3)
        u, v, w = tx, ty, tz
    end
end

-- On the east beach the sand falls along world X. Rotate the model around Z at the anchor.
function Slope:box(x,y,z, w,h,d, color,angle)
    assert(not angle)
    self.g:box(self.x + x*self.c - y*self.s,self.y + y*self.c + x*self.s,self.z + z, w,h,d,color,0,0,self.roll)
end

function Slope:tri(x,y,z, u,v,w, a,b,d, color)
    local c, s = self.c, self.s
    self.g:triangle(self.x+x*c-y*s,self.y+y*c+x*s,self.z+z, self.x+u*c-v*s,self.y+v*c+u*s,self.z+w,
                    self.x+a*c-b*s,self.y+b*c+a*s,self.z+d,color)
end

function Slope:tube(x,y,z, u,v,w, r,tip,sides,color)
    local c, s = self.c, self.s
    self.g:tube(self.x+x*c-y*s,self.y+y*c+x*s,self.z+z, self.x+u*c-v*s,self.y+v*c+u*s,self.z+w,
                r,tip,sides,color)
end

function Slope:ball(x,y,z, r,color,height)
    self.g:oval(self.x+x*self.c-y*self.s,self.y+y*self.c+x*self.s,self.z+z, r,height or r,r,6,color)
end

return Kit
