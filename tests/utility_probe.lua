local clear = require("games.linden.vehicles.glass").clear
local quad = require("games.linden.vehicles.surfaces").quad
local Probe = {}
Probe.__index = Probe

function Probe.new(car, level, paint, accent)
    local self = setmetatable({car = car, faces = {}, colors = {}, count = 0}, Probe)
    car.build(self, level, paint, accent)
    return self
end

local function point(car, x,y,z)
    assert(math.abs(x) <= car.halfWidth and math.abs(z) <= car.halfLength and y > 0 and y <= car.height,
           ("%s outside collision bounds at %.4f, %.4f, %.4f"):format(car.name,x,y,z))
    return {x,y,z}
end

-- Clear glass blocks no view.
function Probe:triangle(x,y,z, u,v,w, a,b,c, color)
    if color == clear then return end
    local nx = (v-y)*(c-z)-(w-z)*(b-y)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local nz = (u-x)*(b-y)-(v-y)*(a-x)
    assert(nx*nx+ny*ny+nz*nz > 1e-14, "Collapsed vehicle panel")
    self.faces[#self.faces+1] = {point(self.car,x,y,z), point(self.car,u,v,w), point(self.car,a,b,c)}
    self.colors[color] = true
    self.count = self.count+1
end

local sides = {{1,4,3,2}, {5,6,7,8}, {1,2,6,5}, {4,8,7,3}, {1,5,8,4}, {2,3,7,6}}
local corners = {{-1,-1}, {1,-1}, {1,1}, {-1,1}}

function Probe:box(x,y,z, w,h,d, color, yaw,pitch,roll)
    assert(w > 0 and h > 0 and d > 0)
    local vertices = {}
    local function turn(a, b, angle)
        if not angle then return a,b end
        local c,s = math.cos(angle),math.sin(angle)
        return a*c-b*s, a*s+b*c
    end
    for side = -1, 1, 2 do
        for _, corner in ipairs(corners) do
            local u,v,t = corner[1]*w/2, corner[2]*h/2, side*d/2
            u,v = turn(u,v,roll)
            t,u = turn(t,u,yaw)
            v,t = turn(v,t,pitch)
            vertices[#vertices+1] = {x+u,y+v,z+t}
        end
    end
    for _, indices in ipairs(sides) do
        local a,b,c,e = unpack(indices)
        quad(self, vertices[a],vertices[b],vertices[c],vertices[e],color)
    end
end

-- A conservative box around each post suffices for clearance checks.
function Probe:tube(x,y,z, u,v,w, r,tip,sides,color)
    local diameter = 2*math.max(r,tip)
    assert(r > 0 and tip > 0 and sides >= 3 and (x ~= u or y ~= v or z ~= w))
    self:box((x+u)/2, (y+v)/2, (z+w)/2, math.abs(x-u)+diameter, math.abs(y-v)+diameter,
             math.abs(z-w)+diameter, color)
    self.count = self.count-12+4*sides
end

-- Project triangles along an axis. From outside, only the frontmost outward face matters.
function Probe:depth(axis, sign, x, y, limit)
    local i,j = axis%3+1,(axis+1)%3+1
    local result = -math.huge
    for _, face in ipairs(self.faces) do
        local a,b,c = unpack(face)
        local u,v = b[i]-a[i], b[j]-a[j]
        local w,h = c[i]-a[i], c[j]-a[j]
        local det = u*h-v*w
        if det*sign > 1e-10 then
            local s = ((x-a[i])*h-(y-a[j])*w)/det
            local t = (u*(y-a[j])-v*(x-a[i]))/det
            if s >= -1e-8 and t >= -1e-8 and s+t <= 1+1e-8 then
                local depth = sign*(a[axis]+s*(b[axis]-a[axis])+t*(c[axis]-a[axis]))
                if not limit or depth < limit then result = math.max(result, depth) end
            end
        end
    end
    return result
end

return Probe
