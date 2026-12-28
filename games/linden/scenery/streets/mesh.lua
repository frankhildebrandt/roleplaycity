local Terrain = require("games.linden.island.terrain")
local Plan = require("games.linden.island.streets.plan")
local Mesh = {}
Mesh.__index = Mesh

function Mesh.new(g, cell, detail)
    return setmetatable({g = g, x = cell.x, z = cell.z, detail = detail, ground = Terrain.sampler(true)}, Mesh)
end

-- Sample the terrain triangles under the pavement, before the walking height is added.
function Mesh:point(x, z, lift)
    return {x - self.x, self.ground(x, z) + lift, z - self.z}
end

function Mesh:at(r, t, offset, lift)
    local x, z = Plan.point(r, t, offset)
    return self:point(x, z, lift)
end

function Mesh:face(a, b, c, d, color)
    local g = self.g
    if b ~= c then
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    end
    g:triangle(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], color)
end

-- Upward winding in either orientation, also for the tapers beside a refuge.
function Mesh:strip(r, a, b, lo, hi, h, color, shift)
    local p, q = self:at(r, a, lo, h), self:at(r, a, hi, h)
    local u, v = self:at(r, b, lo + (shift or 0), h), self:at(r, b, hi + (shift or 0), h)
    if r.horizontal == (a < b) then self:face(p, q, v, u, color) else self:face(q, p, u, v, color) end
end

return Mesh
