-- Collect the mesh without a window. Curved primitives use conservative bounds.
local clear = require("games.linden.vehicles.glass").clear
local Mesh = {}
Mesh.__index = Mesh

function Mesh.new(spec, level, paint, accent, display, saloon)
    local mesh = setmetatable({faces = 0, colors = {}, spec = spec}, Mesh)
    spec.build(mesh, level, paint, accent, display, saloon)
    return mesh
end

function Mesh:part(lo, hi, color, faces, triangle)
    local spec = self.spec
    assert(lo[1] >= -spec.halfWidth and hi[1] <= spec.halfWidth, "Body wider than collision")
    assert(lo[3] >= -spec.halfLength and hi[3] <= spec.halfLength, "Body longer than collision")
    assert(lo[2] > 0.15 and hi[2] <= spec.height+1e-6, "Ground contact or roof above collision")
    assert(type(color) == "number" and color >= 0 and color < 2^32)
    self.faces, self.colors[color] = self.faces+faces, true
    self[#self+1] = {lo, hi, triangle}
end

local function rotate(w, h, angle)
    if not angle then return w, h end
    local c, s = math.abs(math.cos(angle)), math.abs(math.sin(angle))
    return w*c+h*s, h*c+w*s
end

function Mesh:box(x, y, z, w, h, d, color, yaw, pitch, roll)
    assert(w > 0 and h > 0 and d > 0)
    w, h = rotate(w, h, roll)
    w, d = rotate(w, d, yaw)
    h, d = rotate(h, d, pitch)
    self:part({x-w/2,y-h/2,z-d/2}, {x+w/2,y+h/2,z+d/2}, color, 12)
end

function Mesh:tube(x, y, z, u, v, w, base, tip, n, color)
    local length = math.sqrt((u-x)^2+(v-y)^2+(w-z)^2)
    assert(length > 0 and base > 0 and tip > 0 and n >= 3)
    local function span(a, b)
        local r = math.max(base, tip)*math.sqrt(math.max(0, 1-((b-a)/length)^2))
        return math.min(a,b)-r, math.max(a,b)+r
    end
    local x0, x1 = span(x,u)
    local y0, y1 = span(y,v)
    local z0, z1 = span(z,w)
    self:part({x0,y0,z0}, {x1,y1,z1}, color, n*4)
end

function Mesh:oval(x, y, z, a, b, c, n, color)
    assert(a > 0 and b > 0 and c > 0 and n >= 4)
    self:part({x-a,y-b,z-c}, {x+a,y+b,z+c}, color, n*(math.floor(n/2)-1)*2)
end

-- Clear glass blocks no view.
function Mesh:triangle(x, y, z, u, v, w, p, q, r, color)
    if color == clear then return end
    local lo = {math.min(x,u,p), math.min(y,v,q), math.min(z,w,r)}
    local hi = {math.max(x,u,p), math.max(y,v,q), math.max(z,w,r)}
    local a, b, c = u-x, v-y, w-z
    local d, e, f = p-x, q-y, r-z
    local nx, ny, nz = b*f-c*e, c*d-a*f, a*e-b*d
    local length = math.sqrt(nx*nx+ny*ny+nz*nz)
    assert(length > 1e-8, "Degenerate triangle")
    self:part(lo, hi, color, 1, {{x,y,z}, {a,b,c}, {d,e,f}, {nx/length,ny/length,nz/length}})
end

-- Project a triangle along one axis and interpolate the surface at a probe point.
local function hit(triangle, axis, i, j, u, v)
    local p, a, b = unpack(triangle)
    local det = a[i]*b[j]-b[i]*a[j]
    if math.abs(det) < 1e-12 then return end
    u, v = u-p[i], v-p[j]
    local s, t = (u*b[j]-v*b[i])/det, (a[i]*v-a[j]*u)/det
    if s >= -1e-7 and t >= -1e-7 and s+t <= 1.0000001 then return p[axis]+s*a[axis]+t*b[axis] end
end

function Mesh:edge(axis, side, u, v)
    local i, j, best = axis%3+1, (axis+1)%3+1, -math.huge
    local normal
    for _, part in ipairs(self) do
        local lo, hi, triangle = unpack(part)
        if lo[i] <= u and u <= hi[i] and lo[j] <= v and v <= hi[j] then
            local value = side < 0 and lo[axis] or hi[axis]
            if triangle then value = hit(triangle, axis, i, j, u, v) end
            if value and side*value > best then best, normal = side*value, triangle and triangle[4] end
        end
    end
    return side*best, normal
end

return Mesh
