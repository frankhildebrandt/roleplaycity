local Surface = require("games.linden.island.streets.surface")
local Sections = require("games.linden.island.streets.sections")
local Atlas = require("games.linden.island.atlas")
local Mesh = require("games.linden.scenery.streets.mesh")
local Paving = require("games.linden.scenery.streets.paving")
local paint = require("games.linden.scenery.streets.markings")
local Iron = require("games.linden.scenery.streets.iron")
local Probe = {}
Probe.__index = Probe

-- Check actual triangle interiors, not just vertices sampled by the mesh builder.
function Probe:point(x, y, z)
    local u, v = self.cell.x + x, self.cell.z + z
    local h = self.sample(u, v)
    assert(y > self.mesh.ground(u, v) + 0.001, "Competing surfaces")
    local error = math.abs(y - h)
    self.worst = math.max(self.worst, error)
    assert(error <= 0.011, ("Surface differs by %.4f m at %.3f, %.3f"):format(error, u, v))
end

function Probe:triangle(x, y, z, a, b, c, u, v, w)
    local nx = (b-y)*(w-z) - (c-z)*(v-y)
    local ny = (c-z)*(u-x) - (a-x)*(w-z)
    local nz = (a-x)*(v-y) - (b-y)*(u-x)
    assert(nx*nx + ny*ny + nz*nz > 1e-16, "Degenerate paving triangle")
    assert(ny > -1e-9, "Backwards road paint or paving")
    self.triangles = self.triangles + 1
    if ny < 1e-9 then return end
    self:point((x+a+u)/3, (y+b+v)/3, (z+c+w)/3)
    self:point(0.49*(x+u)+0.02*a, 0.49*(y+v)+0.02*b, 0.49*(z+w)+0.02*c)
end

function Probe:tile(cell, detail)
    self.cell, self.mesh = cell, Mesh.new(self, cell, detail)
    for _, item in ipairs(cell.streets) do
        if Paving[item.kind] then Paving[item.kind](self.mesh, item) end
        if item.kind == "avenue" then Iron.grille(self.mesh, item) end
    end
    paint(self.mesh)
end

-- Sample both sides of each tangent, including the two ends of a convex bend.
local function join(p)
    for _, depth in ipairs({0.06, 0.48, 1.35, Sections.width - 0.02}) do
        local r = p.radius + p.side * depth
        local x, z = p.x + r * p.sx, p.z + r * p.sz
        assert(math.abs(Surface.lift(x, p.z - 0.001) - Surface.lift(x, p.z + 0.001)) < 0.001)
        assert(math.abs(Surface.lift(p.x - 0.001, z) - Surface.lift(p.x + 0.001, z)) < 0.001)
    end
end

-- Also catch a thin gutter clipping a footprint between the integer samples in the island tests.
local function boundary(id, x, z, w, d)
    for u = x - w, x + w, 0.05 do
        assert(Surface.lift(u, z - d) == 0 and Surface.lift(u, z + d) == 0, id)
    end
    for v = z - d, z + d, 0.05 do
        assert(Surface.lift(x - w, v) == 0 and Surface.lift(x + w, v) == 0, id)
    end
end

return function(world, tiles)
    local probe = setmetatable({triangles = 0, worst = 0, sample = world.terrain.sampler()}, Probe)
    for _, p in ipairs(world.objects.venues) do boundary(p.target.id, p.x, p.z, p.rx, p.rz) end
    for _, p in ipairs(Atlas.plots) do boundary(p.id, p.x, p.z, p.w / 2, p.d / 2) end
    for _, p in ipairs(require("games.linden.island.buildings")) do boundary(p.kind, p.x, p.z, p.w / 2, p.d / 2) end
    for _, cell in ipairs(tiles) do
        for _, p in ipairs(cell.streets) do if p.kind == "corner" then join(p) end end
        for detail = 0, 2 do probe:tile(cell, detail) end
    end
    assert(#tiles > 80 and probe.triangles > 50000)
    print(("%d tiles, %d paving and paint triangles, maximum offset %.2f mm")
        :format(#tiles, probe.triangles, probe.worst * 1000))
end
