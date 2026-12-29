local clear = require("games.linden.vehicles.glass").clear
local Mesh = {}
Mesh.__index = Mesh

function Mesh.new()
    return setmetatable({faces = 0, triangles = {}, bounds = {}, colors = {}}, Mesh)
end

local function bounds(self, x, y, z, w, h, d)
    self.bounds[#self.bounds+1] = {x-w,y-h,z-d,x+w,y+h,z+d}
end

local function span(a, b, angle)
    if not angle then return a, b end
    local c, s = math.abs(math.cos(angle)), math.abs(math.sin(angle))
    return a*c+b*s, a*s+b*c
end

function Mesh:add(count, color)
    assert(not self.ready and color and color >= 0)
    self.faces, self.colors[color] = self.faces+count, true
end

-- Clear glass blocks no view.
function Mesh:triangle(x,y,z, a,b,c, u,v,w, color)
    if color == clear then return end
    local dx, dy, dz = a-x, b-y, c-z
    local nx, ny, nz = dy*(w-z)-dz*(v-y), dz*(u-x)-dx*(w-z), dx*(v-y)-dy*(u-x)
    local length = math.sqrt(nx*nx+ny*ny+nz*nz)
    assert(length > 1e-7, "Degenerate panel")
    self:add(1, color)
    self.triangles[#self.triangles+1] = {{x,y,z},{a,b,c},{u,v,w}, color = color,
                                        normal = {nx/length,ny/length,nz/length}}
    self.bounds[#self.bounds+1] = {math.min(x,a,u),math.min(y,b,v),math.min(z,c,w),
                                  math.max(x,a,u),math.max(y,b,v),math.max(z,c,w)}
end

function Mesh:box(x,y,z, w,h,d, color, yaw,pitch,roll)
    assert(w > 0 and h > 0 and d > 0)
    self:add(12, color)
    w, h = span(w,h,roll)
    h, d = span(h,d,pitch)
    w, d = span(w,d,yaw)
    bounds(self, x,y,z, w/2,h/2,d/2)
end

function Mesh:oval(x,y,z, w,h,d,n, color)
    assert(w > 0 and h > 0 and d > 0)
    self:add(2*n*(math.floor(n/2)-1), color)
    bounds(self, x,y,z, w,h,d)
end

function Mesh:tube(x,y,z, a,b,c, r,s,n, color)
    local length2 = (x-a)^2+(y-b)^2+(z-c)^2
    assert(length2 > 0 and r > 0 and s > 0)
    self:add(n*4, color)
    local function extent(d)
        return math.abs(d)/2 + math.max(r,s)*math.sqrt(math.max(0,1-d*d/length2))
    end
    bounds(self, (x+a)/2,(y+b)/2,(z+c)/2, extent(x-a),extent(y-b),extent(z-c))
end

function Mesh:smooth(degrees)
    assert(not self.ready and not self.angle and degrees > 0 and degrees < 90)
    self.angle = degrees
end

function Mesh:upload()
    assert(self.faces > 0 and self.angle and not self.ready)
    self.ready = true
end

-- Only outward-facing triangles on the mounting plane can support an insert.
local function covers(mesh, axis, plane, x, y)
    local u = axis == 3 and 1 or 3
    local sign = (plane > 0 and 1 or -1)*(axis == 3 and 1 or -1)
    for _, face in ipairs(mesh.triangles) do
        local inside = true
        for i = 1, 3 do
            local a, b = face[i], face[i%3+1]
            local cross = (b[u]-a[u])*(y-a[2]) - (b[2]-a[2])*(x-a[u])
            if math.abs(a[axis]-plane) > 1e-6 or sign*cross < -1e-8 then inside = false break end
        end
        if inside then return true end
    end
end

local function patch(mesh, label, axis, plane, x, y, width, height)
    for i = -1, 1 do
        for j = -1, 1 do
            local u, v = x+i*width/2, y+j*height/2
            assert(covers(mesh, axis, plane, u, v), ("%s misses %.3f, %.3f"):format(label,u,v))
        end
    end
end

function Mesh:check(spec, level)
    for side = -1, 1, 2 do
        patch(self,"headlamp",3,spec.lightZ,side*spec.lightX,spec.lightY,0.18,0.052)
        patch(self,"tail lamp",3,spec.tailZ,side*spec.tailX,spec.tailY,0.16,0.06)
        patch(self,"door",1,side*spec.stripeX,spec.stripeZ,spec.stripeY,spec.stripeLength,0.12)
        patch(self,"plate",3,side < 0 and spec.frontZ or spec.rearZ,0,spec.plateY,0.52,0.116)
    end
    local eye = spec.seatY+1.28
    for _, box in ipairs(self.bounds) do
        local x,y,z,u,v,w = unpack(box)
        assert(x >= -spec.halfWidth and u <= spec.halfWidth and z >= -spec.halfLength and w <= spec.halfLength)
        assert(y > 0 and v <= spec.height)
        if y < eye+0.04 and v > eye-0.04 then
            assert(z > spec.seatZ or w < spec.seatZ, "Side window obstructed")
            for side = -1, 1, 2 do
                local seat = side*spec.seatX
                assert(z >= spec.seatZ or x > seat+0.08 or u < seat-0.08, "Windscreen obstructed")
            end
        end
    end
    for _, face in ipairs(self.triangles) do
        for _, p in ipairs(face) do
            local x, y, z = math.abs(p[1]), p[2], math.abs(p[3])
            if x > spec.track-0.33*spec.radius then
                assert((z-spec.axle)^2+(y-spec.radius)^2 > spec.radius^2, "Tyre touches the body")
            end
        end
    end
    local decal = Mesh.new()
    spec.decal(decal, level, 0x123456)
    assert(level == 2 or decal.colors[0x123456])
    for _, face in ipairs(decal.triangles) do
        for _, p in ipairs(face) do
            assert(math.abs(p[1]) > spec.stripeX and p[2] >= 0.33 and p[2] < spec.stripeY-0.06)
            assert(math.abs(p[3]-spec.stripeZ) <= spec.stripeLength/2+1e-6)
        end
    end
end

return Mesh
