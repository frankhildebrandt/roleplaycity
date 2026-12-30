local Materials = require("games.linden.scenery.materials")
local Cover = require("tests.ground_cover")
local Mesh = {grass = Cover.grass, fern = Cover.fern}
Mesh.__index = Mesh

function Mesh.new()
    return setmetatable({triangles = 0, roots = {}, sum = 0, radius = 0, bottom = math.huge, top = -math.huge}, Mesh)
end

function Mesh:plant(x, y, z, h, flex, key, yaw)
    assert(not self.root and h > 0 and flex > 0)
    assert(not key or (key > 0 and key % 1 == 0 and yaw))
    local root = {
        x = x, y = y, z = z, h = h, flex = flex, key = key, yaw = yaw, start = self.triangles,
        radius = 0, bottom = math.huge, top = -math.huge, crown = math.huge, signature = 0,
        c = math.cos(yaw or 0), s = math.sin(yaw or 0),
    }
    self.root = root
    self.roots[#self.roots + 1] = root
    return self.hit
end

function Mesh:still()
    local p = assert(self.root)
    self.root = nil
    if self.hit then
        assert(self.triangles == p.start, "Cache hit rebuilt geometry")
    else
        assert(self.triangles > p.start and p.bottom < 0 and math.abs(p.top - p.h) < 0.00001)
        assert(p.leaves or p.needles, "Missing plant material")
    end
end

-- The picture of a distant tree has no stem to bend. Its root counts like the one of a model.
function Mesh:card(x, y, z, h, yaw, layer, reach, middle)
    assert(not self.root and h > 0 and yaw and layer >= 0 and layer % 1 == 0)
    assert(reach > 0 and reach < 0.33 and middle > 0.2 and middle < 1)
    self.roots[#self.roots + 1] = {
        x = x, y = y, z = z, h = h, yaw = yaw, key = 129 + layer, radius = reach * h, crown = (middle - reach) * h,
        bark = true, leaves = true, needles = true, card = true, signature = 0, flex = 0,
    }
    self.triangles = self.triangles + 2
end

-- Undo scale, yaw and translation to compare independent builds of the same prototype.
function Mesh:point(x, y, z, foliage)
    assert(math.abs(x) < 100 and math.abs(y) < 500 and math.abs(z) < 100)
    self.sum = self.sum + x * 3 + y * 5 + z * 7
    local p = self.root or self
    if self.root then
        x, y, z = x - p.x, y - p.y, z - p.z
        local u, v = x * p.c - z * p.s, z * p.c + x * p.s
        p.signature = p.signature + (3*u + 5*y + 7*v) / p.h
        if foliage then p.crown = math.min(p.crown, y) end
    end
    p.radius = math.max(p.radius, math.sqrt(x*x + z*z))
    p.bottom, p.top = math.min(p.bottom, y), math.max(p.top, y)
end

function Mesh:triangle(x, y, z, u, v, w, a, b, c, color)
    local material = color - color % 0x1000000
    local p = self.root
    if p then
        p.signature = p.signature + color / 0x1000000
        if material == Materials.bark then p.bark = true end
        if material == Materials.leaves then p.leaves = true end
        if material == Materials.needles then p.needles = true end
    end
    local foliage = material == Materials.leaves or material == Materials.needles
    self:point(x, y, z, foliage)
    self:point(u, v, w, foliage)
    self:point(a, b, c, foliage)
    self.triangles = self.triangles + 1
end

-- Only the horizontal hay rolls still need the native capped tube.
function Mesh:tube(x, y, z, u, v, w, base, tip, sides, color)
    assert(not self.root and color and sides >= 3 and base > 0 and tip > 0)
    self:point(x, y, z)
    self:point(u, v, w)
    self.triangles = self.triangles + 4 * sides
end

return Mesh
