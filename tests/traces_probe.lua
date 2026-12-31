local Kit = require("games.linden.scenery.traces.kit")
local Materials = require("games.linden.scenery.materials")
local Probe = {}
Probe.__index = Probe
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
local origin = {x = 0, y = 0, z = 0, yaw = 0}

function Probe.new()
    return setmetatable({
        left = math.huge, right = -math.huge, bottom = math.huge, top = -math.huge,
        back = math.huge, front = -math.huge, triangles = 0, parts = {},
    }, Probe)
end

-- Wind moves cloth and foliage in the shader only, so the marks change no geometry here.
function Probe:vertexCount() return 0 end
function Probe:flag() end
function Probe:hem() end
function Probe:plant() end
function Probe:still() end

function Probe:point(x, y, z)
    assert(abs(x) < 10000 and abs(y) < 1000 and abs(z) < 10000)
    local p = self.current or {left=x, right=x, bottom=y, top=y, back=z, front=z}
    p.left, p.right = min(p.left,x), max(p.right,x)
    p.bottom, p.top = min(p.bottom,y), max(p.top,y)
    p.back, p.front = min(p.back,z), max(p.front,z)
    self.current = p
    self.left, self.right = min(self.left,x), max(self.right,x)
    self.bottom, self.top = min(self.bottom,y), max(self.top,y)
    self.back, self.front = min(self.back,z), max(self.front,z)
end

function Probe:record(kind, count, color, ...)
    local material = color - color % 0x1000000
    assert(color >= 0 and (color < 0x30000000 or material == Materials.iron) and color % 1 == 0)
    local part = {kind, ...}
    part.bounds, part.color = self.current, color
    self.current = nil
    self.parts[#self.parts + 1] = part
    self.triangles = self.triangles + count
end

function Probe:box(x,y,z, w,h,d, color,yaw,pitch,roll)
    assert(min(w,h,d) > 0 and not (pitch and pitch ~= 0))
    if roll then
        local c, s = abs(math.cos(roll)), abs(math.sin(roll))
        w, h = w*c + h*s, w*s + h*c
    end
    local c, s = abs(math.cos(yaw)), abs(math.sin(yaw))
    local dx, dz = (w*c+d*s)/2, (w*s+d*c)/2
    self:point(x-dx,y-h/2,z-dz)
    self:point(x+dx,y+h/2,z+dz)
    self:record("box",12,color, x,y,z, x+dx,y+h/2,z+dz, x+w*math.cos(yaw)/2,y,z-w*math.sin(yaw)/2)
end

function Probe:oval(x,y,z, rx,ry,rz, sides,color)
    assert(min(rx,ry,rz) > 0 and sides >= 4)
    self:point(x-rx,y-ry,z-rz)
    self:point(x+rx,y+ry,z+rz)
    self:record("oval",2*sides*(math.floor(sides/2)-1),color, x,y,z, x+rx,y+ry,z+rz)
end

-- Project each circular cap onto the world axes, including diagonal and tapered tubes.
function Probe:tube(x,y,z, u,v,w, r,tip,sides,color)
    local length = sqrt((u-x)^2+(v-y)^2+(w-z)^2)
    assert(length > 1e-6 and r > 0 and tip >= 0 and sides >= 3)
    local function extent(a) return sqrt(max(0, 1-(a/length)^2)) end
    local dx, dy, dz = extent(u-x), extent(v-y), extent(w-z)
    for s = -1, 1, 2 do
        self:point(x+s*r*dx,y+s*r*dy,z+s*r*dz)
        self:point(u+s*tip*dx,v+s*tip*dy,w+s*tip*dz)
    end
    self:record("tube",sides*(tip > 0 and 4 or 2),color, x,y,z, u,v,w, x+r*dx,y+r*dy,z+r*dz,
                u+tip*dx,v+tip*dy,w+tip*dz)
end

function Probe:triangle(x,y,z, u,v,w, a,b,c,color)
    local nx, ny, nz = (v-y)*(c-z)-(w-z)*(b-y), (w-z)*(a-x)-(u-x)*(c-z), (u-x)*(b-y)-(v-y)*(a-x)
    assert(nx^2+ny^2+nz^2 > 1e-14, "Collapsed face")
    self:point(x,y,z)
    self:point(u,v,w)
    self:point(a,b,c)
    self:record("triangle",1,color, x,y,z, u,v,w, a,b,c)
end

-- Compare shape irrespective of colour, model size, translation and draw order.
function Probe:signature()
    local lines = {}
    local function unit(x, a, b)
        return math.floor((x-a)*10000/max(b-a,1e-7)+0.5)
    end
    for _, part in ipairs(self.parts) do
        local line = {part[1]}
        for i = 2, #part, 3 do
            line[#line+1] = unit(part[i],self.left,self.right)
            line[#line+1] = unit(part[i+1],self.bottom,self.top)
            line[#line+1] = unit(part[i+2],self.back,self.front)
        end
        lines[#lines+1] = table.concat(line,",")
    end
    table.sort(lines)
    return table.concat(lines,"/")
end

function Probe:same(other)
    if self.triangles ~= other.triangles or #self.parts ~= #other.parts then return false end
    for i, a in ipairs(self.parts) do
        local b = other.parts[i]
        if a.color ~= b.color or #a ~= #b then return false end
        for j, v in ipairs(a) do
            if type(v) == "number" then
                if abs(v-b[j]) > 1e-8 then return false end
            elseif v ~= b[j] then return false end
        end
    end
    return true
end

function Probe.model(draw, site)
    local g = Probe.new()
    draw(Kit.new(g, origin, site or origin))
    return g
end

return Probe
