local Placements = require("engine.world.objects")
local Objects = require("engine.client.objects")
local Bench = {}

-- A separate placement index keeps all virtual collisions and seats out of the game world.
-- Both runs use the same camera and ten LOD0 houses around the same seating area.
function Bench.stage(client, plot, chairs)
    local world, camera, scene = client.world, client.camera, client.scene
    local placements = Placements.new(48, function(x, z) return world:height(x, z) end)
    for _, id in ipairs({"seehaus", "stuhl"}) do
        local shape = world.objects.library[id]
        assert(shape.levels, "Benchmark requires the imported " .. id .. " GLB")
        placements.library[id] = shape
    end
    local site = placements:group(plot)
    for _, sign in ipairs({-1, 1}) do
        site:place("seehaus", {x = sign * 8.5, z = -16})
        for _, x in ipairs({21, 38}) do
            site:row("seehaus", {x = sign * x, z = -2.5, count = 2, dz = 13})
        end
    end
    local columns = chairs / 20
    for row = 0, 19 do
        site:row("stuhl", {x = -11.52, z = 15.5 - row * 1.15, count = columns, dx = 23.04 / (columns - 1)})
    end
    local original, place = scene.objects, camera.place
    scene.objects = Objects.new(placements)
    local y = world:height(plot.x, plot.z)
    function camera:place()
        self.inside = true
        self.eye = {x = plot.x, y = y + 66, z = plot.z + 17}
        self.target = {x = plot.x, y = y, z = plot.z}
    end
    return function()
        scene.objects:update({x = 100000, z = 100000})
        scene.objects, camera.place = original, place
    end
end

-- Count only actual GLB submissions in the colour pass. Each material primitive draws
-- once per stream, regardless of instance count. Terrain, avatars and shadows are excluded.
function Bench.measure(scene)
    local objects, renderer = scene.objects, scene.renderer
    local draw = objects.draw
    local totals = {instances = 0, batches = 0, triangles = 0, lod = {0, 0, 0}}
    local levels, proxy = {}, {}
    function proxy:draw(...) renderer:draw(...) end
    function proxy:objects(model, level, stream)
        if not levels[model] then
            for shape, asset in pairs(objects.cache) do
                if asset.model == model then levels[model] = shape.levels break end
            end
        end
        local stats = levels[model][level + 1]
        local count = #stream / 5
        totals.instances = totals.instances + count
        totals.batches = totals.batches + stats.batches
        totals.triangles = totals.triangles + stats.triangles * count
        totals.lod[level + 1] = totals.lod[level + 1] + count
        renderer:objects(model, level, stream)
    end
    function objects:draw(target, camera, shadow)
        draw(self, shadow and target or proxy, camera, shadow)
    end
    return function()
        objects.draw = draw
        return totals
    end
end

return Bench
