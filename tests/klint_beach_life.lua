-- Chairs, groynes, fences and towels on South Sands stand on dry land, out of the way and with a body where they block.
local Game = require("games.linden")
local Terrain = require("games.linden.island.terrain")
local Life = require("games.linden.klint.beach.life")
local Path = require("games.linden.klint.beach.path")
local Tides = require("games.linden.klint.tides.grounds")
local Trails = require("games.linden.klint.beach.trails")
local world = require("engine.world").new(Game.layout)

local kinds = {}
for _, site in ipairs(Life.sites) do
    local where = ("%d / %d"):format(site.x, site.z)
    assert(select(2, Terrain.sample(site.x, site.z)) ~= "sea", "Under water at " .. where)
    assert(Path.nearest(site.x, site.z) > 3 and not Tides.taken(site.x, site.z, 1), "In the way at " .. where)
    assert(Life.taken(site.x, site.z, 0))
    kinds[site.kind] = (kinds[site.kind] or 0) + 1
end
for _, box in ipairs(Life.solids) do
    assert(box.w > 0 and box.d > 0 and box.h > 0)
    if Terrain.height(box.x, box.z) > Terrain.sea + 0.3 then
        assert(world:blocked(box.x, box.z, Game.radius), ("Nothing stops at %.1f / %.1f"):format(box.x, box.z))
    end
end
local n = 0
for _ in pairs(kinds) do n = n + 1 end
assert(n == 7)

local triangles, prints = {0, 0, 0, 0}, 0
world.grid:visit(540, 12840, 1330, 13140, function(cell)
    local last = math.huge
    for detail = 0, 3 do
        local g = Geometry.new()
        Life.draw(g, cell, detail)
        assert(g:triangles() <= last, "Detail grows with the distance")
        last = g:triangles()
        triangles[detail+1] = triangles[detail+1] + last
    end
    local g = Geometry.new()
    Trails.draw(g, cell)
    prints = prints + g:triangles() / 12
end)
assert(prints > 400 and triangles[4] > 0)
print(("Klint beach · %d places, %d footprints, LOD 0–3 · %s triangles"):format(#Life.sites, prints, table.concat(triangles, ", ")))
