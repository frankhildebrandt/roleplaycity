local clear = require("games.linden.vehicles.glass").clear
local Mesh = {}
Mesh.__index = Mesh
local abs, min, max = math.abs, math.min, math.max

function Mesh.new(spec)
    return setmetatable({spec = spec, faces = {}, bounds = {}, count = 0, colors = {}}, Mesh)
end

function Mesh:point(x, y, z)
    local s = self.spec
    assert(abs(x) <= s.halfWidth and y > 0 and y <= s.height and abs(z) <= s.halfLength,
        ("%s outside chassis at %.3f, %.3f, %.3f"):format(s.name,x,y,z))
    return {x,y,z}
end

-- Clear glass blocks no view.
function Mesh:triangle(x,y,z, u,v,w, a,b,c, color)
    if color == clear then return end
    local i, j, k = u-x,v-y,w-z
    local l, m, n = a-x,b-y,c-z
    assert((j*n-k*m)^2+(k*l-i*n)^2+(i*m-j*l)^2 > 1e-14, "Degenerate triangle")
    self.faces[#self.faces+1] = {self:point(x,y,z),self:point(u,v,w),self:point(a,b,c)}
    self.colors[color], self.count = true, self.count+1
end

-- Conservatively bound the few solid primitives. The skin itself is sampled triangle by triangle.
function Mesh:solid(x,y,z, dx,dy,dz, color, count)
    self.bounds[#self.bounds+1] = {self:point(x-dx,y-dy,z-dz), self:point(x+dx,y+dy,z+dz)}
    self.colors[color], self.count = true, self.count+count
end

local function rotated(a, b, angle)
    local c, s = abs(math.cos(angle)), abs(math.sin(angle))
    return a*c+b*s, a*s+b*c
end

-- Equal outward faces fight for depth. Touching edges and opposite faces at joints are fine.
local function checkFaces(a, b)
    for axis = 1, 3 do
        local i, j = axis%3+1, (axis+1)%3+1
        local width = min(a[2][i],b[2][i])-max(a[1][i],b[1][i])
        local height = min(a[2][j],b[2][j])-max(a[1][j],b[1][j])
        if width > 1e-6 and height > 1e-6 then
            for side = 1, 2 do
                assert(abs(a[side][axis]-b[side][axis]) > 1e-6,
                    ("Coplanar vehicle panels %06x/%06x"):format(a.color,b.color))
            end
        end
    end
end

function Mesh:box(x,y,z, w,h,d, color, yaw,pitch,roll)
    if yaw then w,d = rotated(w,d,yaw) end
    if pitch then h,d = rotated(h,d,pitch) end
    if roll then w,h = rotated(w,h,roll) end
    self:solid(x,y,z,w/2,h/2,d/2,color,12)
    if yaw or pitch or roll then return end
    local box = self.bounds[#self.bounds]
    box.color = color
    for _, other in ipairs(self.bounds) do
        if other.color and other.color ~= color then checkFaces(box,other) end
    end
end

function Mesh:tube(x,y,z, u,v,w, r,t,n, color)
    local radius = max(r,t)
    self:solid((x+u)/2,(y+v)/2,(z+w)/2, abs(x-u)/2+radius,abs(y-v)/2+radius,
        abs(z-w)/2+(x == u and y == v and 0 or radius),color,4*n)
end

function Mesh:oval(x,y,z, w,h,d,n, color)
    self:solid(x,y,z,w,h,d,color,2*n*(math.floor(n/2)-1))
end

-- Intersect an axis-parallel line in the two remaining coordinates, returning outward distance.
function Mesh:surface(axis, u, v, sign, limit)
    local i, j, best = axis%3+1, (axis+1)%3+1, -math.huge
    local function hit(depth)
        if not limit or depth <= limit then best = max(best, sign*depth) end
    end
    for _, box in ipairs(self.bounds) do
        local a, b = box[1], box[2]
        if u >= a[i] and u <= b[i] and v >= a[j] and v <= b[j] then
            hit(a[axis])
            hit(b[axis])
        end
    end
    for _, face in ipairs(self.faces) do
        local a, b, c = face[1], face[2], face[3]
        if u >= min(a[i],b[i],c[i]) and u <= max(a[i],b[i],c[i]) then
            local x, y = b[i]-a[i], b[j]-a[j]
            local h, k = c[i]-a[i], c[j]-a[j]
            local det = x*k-y*h
            if abs(det) > 1e-10 then
                local t = ((u-a[i])*k-(v-a[j])*h)/det
                local l = (x*(v-a[j])-y*(u-a[i]))/det
                if t >= -1e-7 and l >= -1e-7 and t+l <= 1.0000001 then
                    hit((1-t-l)*a[axis]+t*b[axis]+l*c[axis])
                end
            end
        end
    end
    return best
end

return Mesh
