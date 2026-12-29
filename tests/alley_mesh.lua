local Alleys = require("games.linden.island.alleys")
local Lanes = require("games.linden.island.lanes")
local Terrain = require("games.linden.island.terrain")
local drape = require("games.linden.scenery.alleys")
local courses = require("games.linden.scenery.alleys.courses")
local min, max, abs = math.min, math.max, math.abs

-- Check the complete, clipped mesh, including mixed-height cells on the stream seams.
local mesh = {count = 0, area = 0}
local height = Terrain.sampler(true)
local function vertex(x, y, z)
    assert(abs(y-height(x,z)-0.006) < 0.00001, "Paving left the terrain")
    assert(Lanes.nearest(x,z) >= -0.0001, "Paving extends into a driving lane")
end

function mesh:triangle(x, y, z, u, h, v, a, b, c)
    local area = ((v-z)*(a-x) - (u-x)*(c-z))/2
    assert(area > 0, "Reversed or empty paving triangle")
    local nx = (h-y)*(c-z) - (v-z)*(b-y)
    local nz = (u-x)*(b-y) - (h-y)*(a-x)
    local rise = math.sqrt(nx*nx + nz*nz)/(2*area)
    if rise > 0.5 then
        error(("Bank too steep under paving at %.3f, %.3f"):format(x,z))
    end
    vertex(x,y,z)
    vertex(u,h,v)
    vertex(a,b,c)
    vertex((x+u+a)/3, (y+h+b)/3, (z+v+c)/3)
    assert(Alleys.near((x+u+a)/3, (z+v+c)/3))
    self.area, self.count = self.area + area, self.count + 1
end

-- Even where paths overlap, the disjoint courses must cover every original strip in full.
local function coverage(tile, list, faces)
    for _, p in ipairs(list) do
        local x1, z1 = max(tile.x,p.x1), max(tile.z,p.z1)
        local x2, z2 = min(tile.x+tile.size,p.x2), min(tile.z+tile.size,p.z2)
        local area = 0
        for _, q in ipairs(faces) do
            local w = max(0, min(x2,q.x2)-max(x1,q.x1))
            local d = max(0, min(z2,q.z2)-max(z1,q.z1))
            area = area + w*d
        end
        assert(abs(area-(x2-x1)*(z2-z1)) < 0.0001, "Incomplete paving at a junction")
    end
end

local function patch(tile, list)
    local expected, faces = 0, courses(list, tile)
    coverage(tile, list, faces)
    if #faces == 0 then return false end
    assert(tile.z ~= -24 or tile.x < -72 or tile.x > 24, "Quay has its own pavement")
    for i, p in ipairs(faces) do
        for j = 1, i-1 do
            local q = faces[j]
            assert(min(p.x2,q.x2) <= max(p.x1,q.x1) or min(p.z2,q.z2) <= max(p.z1,q.z1),
                   "Overlapping paving courses")
        end
        expected = expected + (p.x2-p.x1)*(p.z2-p.z1)
    end
    local samples, n = {}, tile.size/Terrain.step + 1
    for z = tile.z, tile.z+tile.size, Terrain.step do
        for x = tile.x, tile.x+tile.size, Terrain.step do
            local i = #samples
            samples[i+1] = Terrain.sample(x,z)
            for k = 2, 6 do samples[i+k] = 0 end
        end
    end
    local start = mesh.area
    drape(mesh, tile, samples, n)
    assert(abs(mesh.area-start-expected) < 0.0001, "Gap at a terrain cut")
    return true
end

local size, count = Alleys.tiles.size, 0
for key, list in pairs(Alleys.tiles) do
    if type(key) == "number" then
        local row = math.floor((key+32768)/65536)
        local col = key-65536*row
        if patch({x = (col-0.5)*size, z = (row-0.5)*size, size = size}, list) then count = count+1 end
    end
end
print(("Paving %d patches, %d triangles, %.1f m²"):format(count, mesh.count, mesh.area))
