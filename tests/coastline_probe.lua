-- Record the Kit primitives in the same world axes as collision, including roof pitches.
local Materials = require("games.linden.scenery.materials")
local Probe = {}
Probe.__index = Probe
local abs, min, max = math.abs, math.min, math.max
local epsilon = 1e-6

function Probe.new(b, detail, surfaces)
    return setmetatable({
        b = b, detail = detail, count = 0, planes = surfaces and {}, glass = {}, boxes = {},
        low = math.huge, high = -math.huge, wall = {}, party = {}, eave = 0, overhang = 0,
    }, Probe)
end

-- The wind moves cloth in the shader only, so the marks change nothing here.
function Probe:vertexCount() return 0 end
function Probe:flag() end
function Probe:hem() end

function Probe:point(x, y, z)
    local b = self.b
    local dx, dy, dz = x-b.x, y-b.y, z-b.z
    assert(dy >= -1.5-epsilon and dy <= b.h+epsilon, "Height outside the planned envelope")
    self.low, self.high = min(self.low, dy), max(self.high, dy)
    if abs(dx) <= b.w/2+epsilon and abs(dz) <= b.d/2+epsilon then return end
    local side, front = abs(dx)-b.w/2, dz*b.facing-b.d/2
    if b.yaw == 90 then side, front = abs(dz)-b.d/2, dx*b.facing-b.w/2 end
    assert(b.kind == "frontage" and dy >= 2.55 and side <= epsilon and front > 0 and front <= 1.8,
           ("Outside footprint at %.5f, %.5f, %.5f"):format(dx,dy,dz))
    self.overhang = max(self.overhang, front)
end

-- Sweep the three edges of each triangle as separating axes. A shared edge is harmless.
local function separate(a, b)
    for i = 1, 5, 2 do
        local j = (i+1)%6+1
        local u, v = a[i+1]-a[j+1], a[j]-a[i]
        local a1, a2, a3 = u*a[1]+v*a[2], u*a[3]+v*a[4], u*a[5]+v*a[6]
        local b1, b2, b3 = u*b[1]+v*b[2], u*b[3]+v*b[4], u*b[5]+v*b[6]
        if max(a1,a2,a3) <= min(b1,b2,b3)+epsilon or max(b1,b2,b3) <= min(a1,a2,a3)+epsilon then
            return true
        end
    end
end

local function plane(self, axis, depth, x, y, u, v, a, h, color)
    local key = ("%d/%d"):format(axis, math.floor(depth*1e5+0.5))
    local faces = self.planes[key] or {}
    local face = {x,y,u,v,a,h,color}
    for _, other in ipairs(faces) do
        if other[7] ~= color and not separate(face,other) and not separate(other,face) then
            error(("Coplanar faces at %s, point (%.4f, %.4f), colours %x / %x"):format(
                  key,x,y,color,other[7]))
        end
    end
    faces[#faces+1], self.planes[key] = face, faces
end

local function rectangle(self, axis, depth, x, y, u, v, color)
    plane(self, axis, depth, x-u,y-v, x+u,y-v, x+u,y+v, color)
    plane(self, axis, depth, x-u,y-v, x+u,y+v, x-u,y+v, color)
end

function Probe:box(x, y, z, w, h, d, color, yaw, pitch, roll)
    assert(w > 0 and h > 0 and d > 0 and yaw == 0 and pitch*roll == 0)
    local a, b = abs(math.sin(pitch)), abs(math.cos(pitch))
    local r, t = abs(math.sin(roll)), abs(math.cos(roll))
    local dx, dy, dz = (t*w+r*h)/2, (r*w+b*t*h+a*d)/2, (a*h+b*d)/2
    self.count = self.count+12
    self:point(x-dx, y-dy, z-dz)
    self:point(x+dx, y-dy, z+dz)
    self:point(x+dx, y+dy, z+dz)
    if h >= 4 and y-dy < self.b.y then
        local b = self.b
        local west, south = x-dx-b.x+b.w/2, z-dz-b.z+b.d/2
        local join = b.yaw == 90 and 3 or 1
        if join == 1 and w < 1 and d >= b.d-1 then
            if abs(west) < epsilon then self.party[-join] = true end
            if abs(west+w-b.w) < epsilon then self.party[join] = true end
        elseif join == 3 and d < 1 and w >= b.w-1 then
            if abs(south) < epsilon then self.party[-join] = true end
            if abs(south+d-b.d) < epsilon then self.party[join] = true end
        end
    end
    assert(not Materials.isPane(color), "Glass must be one outward face")
    if pitch ~= 0 or roll ~= 0 then return end
    if h >= 0.48 and y >= self.b.y+2.9 then
        self.boxes[#self.boxes+1] = {x=x, y=y, z=z, dx=dx, dy=dy, dz=dz}
    end
    if self.planes then
        for sign = -1, 1, 2 do
            rectangle(self, sign, x+sign*dx, z,y,dz,dy,color)
            rectangle(self, sign*2, y+sign*dy, x,z,dx,dz,color)
            rectangle(self, sign*3, z+sign*dz, x,y,dx,dy,color)
        end
    end
end

-- An inscribed square catches end caps flush with a gable, regardless of polygon orientation.
local function caps(self, axis, from, to, u, v, r, tip, sides, color)
    if to < from then axis = -axis end
    local scale = math.cos(math.pi/sides)/math.sqrt(2)
    rectangle(self, -axis, from, u, v, r*scale, r*scale, color)
    rectangle(self, axis, to, u, v, tip*scale, tip*scale, color)
end

function Probe:tube(x, y, z, u, v, w, r, tip, sides, color)
    local length = math.sqrt((x-u)^2+(y-v)^2+(z-w)^2)
    assert(length > epsilon and min(r,tip) > 0 and sides >= 3)
    self.count = self.count+4*sides
    local function extent(delta) return math.sqrt(max(0,1-(delta/length)^2)) end
    local dx, dy, dz = extent(x-u), extent(y-v), extent(z-w)
    for sign = -1, 1, 2 do
        self:point(x+sign*r*dx, y-r*dy, z+sign*r*dz)
        self:point(u+sign*tip*dx, v-tip*dy, w+sign*tip*dz)
        self:point(x+sign*r*dx, y+sign*r*dy, z+sign*r*dz)
        self:point(u+sign*tip*dx, v+sign*tip*dy, w+sign*tip*dz)
    end
    if not self.planes then return end
    if y == v and z == w then caps(self, 1, x, u, z, y, r, tip, sides, color) end
    if x == u and z == w then caps(self, 2, y, v, x, z, r, tip, sides, color) end
    if x == u and y == v then caps(self, 3, z, w, x, y, r, tip, sides, color) end
end

function Probe:triangle(x, y, z, u, v, w, a, h, c, color)
    self.count = self.count+1
    self:point(x,y,z)
    self:point(u,v,w)
    self:point(a,h,c)
    local nx = (v-y)*(c-z)-(w-z)*(h-y)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local nz = (u-x)*(h-y)-(v-y)*(a-x)
    assert(nx*nx+ny*ny+nz*nz > 1e-12, "Collapsed triangle")
    if self.planes and y == v and v == h then
        plane(self, ny < 0 and -2 or 2, y, x,z,u,w,a,c,color)
    end
    local side, front = x == u and u == a, z == w and w == c
    if not side and not front then return end
    local normal = side and nx or nz
    local axis = (side and 1 or 3) * (normal < 0 and -1 or 1)
    local b = self.b
    local depth = side and x-b.x or z-b.z
    if self.planes then
        if side then plane(self, axis, x, z,y,w,v,c,h,color)
        else plane(self, axis, z, x,y,u,v,a,h,color) end
    end
    if Materials.isPane(color) then
        assert(normal*depth > 0, "Inward pane")
        self.glass[axis] = (self.glass[axis] or 0)+1
    end
    local offset = (side == (b.yaw == 90)) and 0.48 or 0.31
    local wall = (side and b.w or b.d)/2-offset
    if abs(abs(depth)-wall) < epsilon then
        assert(normal*depth > 0, "Inward facade")
        self.wall[axis] = (self.wall[axis] or 0)+abs(normal)/2
        self.eave = max(self.eave, max(y,v,h)-b.y)
    end
end

return Probe
