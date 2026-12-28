local abs, sin, cos, sqrt = math.abs, math.sin, math.cos, math.sqrt
local min, max = math.min, math.max
local Probe = {}
Probe.__index = Probe

function Probe.build(make, ...)
    local g = setmetatable({
        faces = 0, colors = {}, width = 0, sweep = 0,
        low = math.huge, high = -math.huge, front = math.huge, rear = -math.huge,
    }, Probe)
    make(g, ...)
    assert(g.faces > 0, "Empty cycle part")
    return g
end

function Probe:count(n, color)
    assert(color >= 0 and color <= 0xffffffff and color%1 == 0)
    self.colors[color] = true
    self.faces = self.faces + n
end

function Probe:point(x, y, z)
    assert(abs(x) < 2 and abs(y) < 2 and abs(z) < 2, "Invalid local coordinate")
    self.width = max(self.width, abs(x))
    self.sweep = max(self.sweep, sqrt(x*x+z*z))
    self.low, self.high = min(self.low, y), max(self.high, y)
    self.front, self.rear = min(self.front, z), max(self.rear, z)
end

function Probe:triangle(x, y, z, u, v, w, a, b, c, color)
    local nx = (v-y)*(c-z)-(w-z)*(b-y)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local nz = (u-x)*(b-y)-(v-y)*(a-x)
    assert(nx*nx+ny*ny+nz*nz > 1e-14, "Collapsed cycle triangle")
    self:count(1, color)
    self:point(x,y,z)
    self:point(u,v,w)
    self:point(a,b,c)
end

function Probe:oval(x, y, z, w, h, d, n, color)
    assert(min(w,h,d) > 0 and n >= 4 and n <= 32)
    self:count(n*(math.floor(n/2)-1)*2, color)
    self:point(x-w,y-h,z-d)
    self:point(x+w,y+h,z+d)
end

-- Use the native box's local roll, yaw and pitch order for all eight corners.
function Probe:box(x, y, z, w, h, d, color, yaw, pitch, roll)
    assert(min(w,h,d) > 0)
    self:count(12, color)
    local a, b, c = roll or 0, yaw or 0, pitch or 0
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do
            for k = -1, 1, 2 do
                local u, v, t = i*w/2, j*h/2, k*d/2
                u, v = u*cos(a)-v*sin(a), u*sin(a)+v*cos(a)
                u, t = u*cos(b)+t*sin(b), t*cos(b)-u*sin(b)
                self:point(x+u, y+v*cos(c)-t*sin(c), z+v*sin(c)+t*cos(c))
            end
        end
    end
end

-- Project each circular cap onto the three axes instead of padding along the tube.
function Probe:tube(x, y, z, u, v, w, base, tip, n, color)
    local d = (u-x)^2+(v-y)^2+(w-z)^2
    assert(d > 1e-12 and min(base,tip) > 0 and n >= 3 and n <= 64)
    self:count(4*n, color)
    local function extent(a) return sqrt(max(0, 1-a*a/d)) end
    local dx, dy, dz = extent(u-x), extent(v-y), extent(w-z)
    for s = -1, 1, 2 do
        self:point(x+s*base*dx, y+s*base*dy, z+s*base*dz)
        self:point(u+s*tip*dx, v+s*tip*dy, w+s*tip*dz)
    end
end

return Probe
