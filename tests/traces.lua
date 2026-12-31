if not ... then package.path = "./?/init.lua;" .. package.path end

local Traces = require("games.linden.scenery.traces")
local Kit = require("games.linden.scenery.traces.kit")
local Probe = require("tests.traces_probe")
local grid = require("engine.world.grid").new(48, 512, function() end)
local shapes, groups, used = {}, {}, {}
local models, families, catalogCost = 0, 0, 0

-- Identity is geometric. Ignore colour, translation, scale and emission order in the comparison.
for id, model in pairs(Traces.catalog) do
    assert(id:match("^spur_[a-z][a-z0-9_]+$") and #model.group > 0, id)
    local p = Probe.model(model.draw)
    if Geometry then
        local native = Geometry.new()
        model.draw(Kit.new(native, {x=0,z=0}, {x=0,y=0,z=0,yaw=0}))
        assert(native:triangles() == p.triangles, id)
    end
    local shape = p:signature()
    assert(not shapes[shape], id .. " duplicates " .. tostring(shapes[shape]))
    shapes[shape] = id
    assert(p.left >= -1.15 and p.right <= 1.15 and p.right-p.left > 0.02, id)
    assert(p.back >= -1 and p.front <= 1 and p.front-p.back > 0, id)
    assert(p.bottom >= -0.0001 and p.bottom < 0.016 and p.top <= 2.4, id)
    if model.wall then assert(p.back >= 0 and p.back < 0.015 and p.top > 0.1, id) end
    assert(p.triangles >= 3 and p.triangles <= 600, id)
    if not groups[model.group] then families = families+1 end
    groups[model.group] = true
    models, catalogCost = models+1, catalogCost+p.triangles
end
assert(models >= 250 and families >= 20 and catalogCost <= 42000)

local sites, scenes, locations = {}, {}, 0
for _, site in ipairs(Traces.sites) do
    local model = assert(Traces.catalog[site.id])
    assert(site.draw == model.draw and #site.name > 0 and site.yaw == site.yaw, site.id)
    local owner = site.host or site
    local cell = assert(grid:at(owner.x, owner.z))
    local batch = sites[cell.id] or {x=cell.x, z=cell.z, mesh=Probe.new()}
    model.draw(Kit.new(batch.mesh, cell, site))
    sites[cell.id], used[site.id] = batch, true
    if not scenes[site.name] then locations = locations+1 end
    scenes[site.name] = true
end
for id in pairs(Traces.catalog) do assert(used[id], "Unplaced trace " .. id) end

-- Compare direct assembly against the indexed draw before and after a detail change and eviction.
local chunks, total, peak = 0, 0, 0
local function verify(batch)
    local cell = grid:at(batch.x,batch.z)
    local g = Probe.new()
    for detail = 3, 1, -1 do Traces.draw(g, cell, detail) end
    assert(#g.parts == 0 and g.triangles == 0)
    Traces.draw(g, cell, 0)
    assert(g:same(batch.mesh), ("Lost or duplicated traces at %d/%d"):format(cell.x, cell.z))
end
for _, batch in pairs(sites) do
    verify(batch)
    total, peak = total+batch.mesh.triangles, math.max(peak, batch.mesh.triangles)
    chunks = chunks+1
end
grid:prune({}, 0)
for _, batch in pairs(sites) do verify(batch) end
assert(chunks >= 35 and locations >= 60 and total < 70000 and peak <= 5000)

require("tests.traces_placement")
require("tests.traces_shipyard")
print(("Traces: %d models in %d groups, %d catalog triangles, %d placements at %d sites in %d cells, " ..
       "%d triangles, %d per cell at most"):format(
       models, families, catalogCost, #Traces.sites, locations, chunks, total, peak))
