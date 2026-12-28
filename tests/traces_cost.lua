local Scenery = require("games.linden.scenery")
local Traces = require("games.linden.scenery.traces")
local Tiles = require("engine.client.tiles")
local World = require("engine.world")
local layout = require("games.linden.layout")
local draw = Traces.draw
local function empty() end

window.open(640, 360, "Lindenholm · Inselspuren", true)
window.limit(0)
assert(not window.visible())

-- Interleave the reference and the complete scene, swapping the order on every repeat.
local function measure(label, run, near)
    local samples = {{name = "ohne"}, {name = "mit"}}
    for i = 1, 25 do
        for offset = 0, 1 do
            local j = (i+offset)%2+1
            local sample = samples[j]
            Traces.draw = j == 1 and empty or draw
            collectgarbage()
            local bytes, count, elapsed = run()
            if i > 4 then sample[#sample+1] = elapsed * 1000 end
            assert(not sample.bytes or sample.bytes == bytes and sample.count == count, "Inconsistent geometry")
            sample.bytes, sample.count = bytes, count
        end
    end
    Traces.draw = draw
    local before, after = unpack(samples)
    assert(before.count == after.count)
    assert(near and after.bytes > before.bytes or not near and after.bytes == before.bytes)
    for _, sample in ipairs(samples) do
        table.sort(sample)
        print(("%-20s %-4s %3d meshes  %9d bytes  median %7.3f ms  p95 %7.3f ms"):format(
            label, sample.name, sample.count, sample.bytes, sample[11], sample[20]))
    end
end

-- Force fresh construction and upload at the same sites, independent of the cache.
local grid = World.new(layout).grid
local cells = {}
for _, point in ipairs({
    {0, 6}, {-48, 1}, {-5, -52}, {-76, -88}, {67, 43}, {-3550, -732},
    {390, 3514}, {386, 3542}, {322, 3514}, {458, 3514}, {3282, -2106}, {815, 1570},
}) do
    cells[#cells+1] = grid:at(point[1], point[2])
end
for detail = 0, 2 do
    measure("LOD " .. detail, function()
        local start, bytes = clock.now(), 0
        for _, cell in ipairs(cells) do
            local mesh = Scenery.tile(cell, detail)
            bytes = bytes + mesh:bytes()
            mesh:release()
        end
        return bytes, #cells, clock.now() - start
    end, detail == 0)
end

-- Include the actual LOD changes, terrain batch assembly and cache misses after a warm starting view.
local function traverse(x, z, dx, dz)
    local bytes, count = 0, 0
    local tiles = Tiles.new(World.new(layout).grid, {
        cacheBytes = Scenery.cacheBytes,
        tile = function(cell, detail)
            local mesh = Scenery.tile(cell, detail)
            bytes, count = bytes + mesh:bytes(), count + 1
            return mesh
        end,
    })
    local function step(i)
        tiles:update({x = x + dx*i, z = z + dz*i}, 10)
        assert(#tiles.queue == 0)
        tiles:view()
    end
    step(0)
    local startZ = tiles.cz
    bytes, count = 0, 0
    local start = clock.now()
    for i = 1, 12 do step(i) end
    assert(tiles.cz ~= startZ)
    for i = 11, 0, -1 do step(i) end
    local elapsed = clock.now() - start
    assert(tiles.cz == startZ)
    tiles:release()
    return bytes, count, elapsed
end

measure("Kai – Markt – Kai", function() return traverse(0, 6, 0, -6) end, true)
measure("Werft – Netzhof", function() return traverse(386, 3470, 0, 6) end, true)

-- Time just the Lua models and native tessellation, before upload and outside the renderer.
local occupied, list = {}, {}
for _, site in ipairs(Traces.sites) do
    local pivot = site.host or site
    local cell = grid:at(pivot.x,pivot.z)
    if not occupied[cell.id] then
        occupied[cell.id] = true
        list[#list+1] = cell
    end
end
local cost, times, peak, total = {}, {}, 0, 0
for i = 1, 25 do
    collectgarbage()
    local elapsed = 0
    for _, cell in ipairs(list) do
        local g = Geometry.new()
        local start = clock.now()
        draw(g, cell, 0)
        local ms = (clock.now()-start)*1000
        if i > 4 then cost[#cost+1] = ms end
        elapsed = elapsed + ms
        if i == 1 then
            peak = math.max(peak, g:triangles())
            total = total+g:triangles()
        end
    end
    if i > 4 then times[#times+1] = elapsed end
end
table.sort(cost)
table.sort(times)
print(("Geometry only: %d cells, %d triangles (peak %d), median %.3f ms, per cell %.3f ms, p95 %.3f ms"):format(
      #list, total, peak, times[11], cost[math.ceil(#cost/2)], cost[math.ceil(#cost*0.95)]))
