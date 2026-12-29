local Grid = require("engine.world.grid")
local Placements = require("engine.world.objects")
local Tiles = require("engine.client.tiles")
local Objects = require("engine.client.objects")
local Horizon = require("games.linden.scenery.horizon")
local Ground = require("games.linden.scenery.ground")
local bounds = require("games.linden.island.atlas").bounds

-- One upload per normal update, with no window, GPU or wall-clock dependency.
local oldClock, geometry, model, patch = clock, Geometry, StaticModel, Ground.patch
local time, uploads, live = 0, 0, {}
clock = {now = function() time = time + 0.005 return time end}
local function mesh(kind)
    local g = {upload = function() end, triangle = function() end, grid = function() end, box = function() end}
    function g:vertexCount() return 0 end
    function g:wallUV() end
    live[g], uploads = kind, uploads + 1
    function g:bytes() return 1024 end
    function g:release()
        assert(live[self], "Mesh released twice")
        live[self] = nil
    end
    return g
end
Geometry = {new = function() return mesh("scenery") end}
StaticModel = {new = mesh}
Ground.patch = function() return mesh("patch") end

local batch = TerrainBatch
TerrainBatch = {}
function TerrainBatch.new()
    local items = {}
    local function add(_, g, x, z, size, near)
        items[#items + 1] = {mesh = g, x = x + size/2, z = z + size/2, size = size, near = near}
    end
    local function draw(_, renderer, x, z, dx, dz, shadow, close, overview)
        assert(overview)
        for _, p in ipairs(items) do
            local distance = math.max(math.abs(p.x - x), math.abs(p.z - z))
            if (not close or p.near) and (shadow == 0 or distance < shadow + p.size/2) then
                renderer:draw(p.mesh)
            end
        end
    end
    local function tile(self, g, x, z, near, doors)
        self[#self + 1] = {mesh = g, x = x, z = z, near = near, doors = doors}
    end
    return {add = add, draw = draw, tile = tile}
end

local function count(items)
    local n = 0
    for _ in pairs(items) do n = n + 1 end
    return n
end

local function submissions(horizon, eye, reflected, shadow)
    local n, renderer = 0, {}
    function renderer:draw(g)
        assert(live[g], "Released mesh submitted")
        n = n + 1
    end
    horizon:draw(renderer, {eye = eye, overview = true, yaw = 0, reflected = reflected}, shadow)
    return n
end

-- Every 48 m cell has one ground provider and one owner for its building silhouettes.
local function coverage(tiles, horizon, x, z, range)
    local ground, reach = {}, ({2200, 3300, 4300, 7250, 12300})[range]
    for _, p in pairs(horizon.patches) do
        assert(live[p.mesh])
        for u = p.x + 24, p.x + p.size - 24, 48 do
            for v = p.z + 24, p.z + p.size - 24, 48 do
                local key = u + v * 65536
                assert(not ground[key], "Overlapping terrain patches")
                ground[key] = p
            end
        end
    end
    assert(count(tiles.loaded) == (2 * range + 3)^2)
    for _, tile in pairs(tiles.loaded) do
        local cell = tile.cell
        local key = cell.x + cell.z * 65536
        assert(live[tile.mesh] and math.max(math.abs(cell.x-x), math.abs(cell.z-z)) <= (range + 1) * 48)
        if cell.j == 0 and math.abs(cell.i) <= 1 then
            assert(not ground[key], "Terrain covers the canal")
            ground[key] = tile
        else
            assert(ground[key].near, "Duplicate skyline")
        end
    end
    local cells = math.floor(reach / 48)
    for i = -cells, cells do
        for j = -cells, cells do
            local u, v = x + i * 48, z + j * 48
            if (i*i + j*j) * 48^2 <= reach^2 and u >= bounds.left and u <= bounds.right
                and v >= bounds.top and v <= bounds.bottom then
                local p = assert(ground[u + v * 65536], "Missing ground")
                if math.max(math.abs(i), math.abs(j)) > range + 1 then
                    assert(not p.near, "Missing distant skyline")
                end
            end
        end
    end
end

local function streaming()
    local grid = Grid.new(48, 512, function() end)
    local tiles = Tiles.new(grid, {tile = function() return mesh("tile") end})
    assert(tiles.now == 0, "A stationary scene needs a valid fade time before streaming")
    local horizon, point = Horizon.new(), {x = 0, y = 2, z = 0}
    local function step(x, warmup, shared)
        point.x = x
        local deadline = tiles:update(point, warmup and 10 or 0)
        horizon:update(point, warmup, tiles, shared and deadline)
    end
    local function quality(range, detail)
        tiles:setQuality(range, detail)
        horizon:setQuality(range, detail)
    end
    step(0, true)
    coverage(tiles, horizon, 0, 0, 2)
    assert(#horizon.rows == 0)
    local total, origin = uploads, grid:get(0, 0).id
    quality(2, 2)
    step(0)
    assert(uploads == total)
    step(26, true)
    assert(tiles.cx == 0)
    local before = uploads
    step(30, false, true)
    assert(uploads == before + 1, "The horizon exceeded the shared budget")
    assert(tiles.pending and horizon.required)
    coverage(tiles, horizon, 0, 0, 2)
    step(18, true)
    assert(not tiles.pending and not horizon.required)
    assert(count(live) == count(tiles.loaded) + count(horizon.patches) + 2)
    step(41, true)
    assert(tiles.loaded[origin].detail == 0)
    step(46, true)
    local previous = tiles.loaded[origin]
    assert(previous.detail == 1)
    step(39, true)
    assert(tiles.loaded[origin] == previous)
    step(35, true)
    assert(tiles.loaded[origin].detail == 0 and not live[previous.mesh])
    quality(1, 1)
    step(35)
    assert(tiles.loaded[origin].detail == 1)
    coverage(tiles, horizon, 48, 0, 2)
    for range = 1, 5 do
        for detail = 1, 4 do
            quality(range, detail)
            step(-240, true)
            coverage(tiles, horizon, -240, 0, range)
            assert(#horizon.rows == ({2, 2, 1, 0, 0})[range])
            assert((horizon.farPlane or 7000) > (range > 3 and 18350 or 6750))
            assert(submissions(horizon, point) == count(horizon.patches) + #horizon.rows + 2)
            local nearby = 0
            for _, p in pairs(horizon.patches) do if p.near then nearby = nearby + 1 end end
            assert(submissions(horizon, point, true) == nearby + 2)
            assert(submissions(horizon, point, false, 40) == 9)
            assert(count(live) == count(tiles.loaded) + count(horizon.patches) + 3)
        end
    end
    quality(1, 1)
    step(-240, true)
    assert(horizon:visibility(time) == 2080)
    tiles.transition = 0.55
    quality(5, 4)
    step(-240)
    assert(horizon.required and horizon:visibility(time) == 2080)
    while horizon.required do
        tiles:update(point, 10)
        horizon:update(point, false, tiles, time + 10)
    end
    local start = tiles.now
    assert(horizon:visibility(start) == 2080)
    assert(math.abs(horizon:visibility(start + 0.275) - 7040) < 0.001)
    assert(horizon:visibility(start + 0.56) == 12000)
    quality(3, 3)
    assert(horizon:visibility(time) == 4090)
    step(-240, true)
    assert(not horizon.farPlane)
    step(-192)
    tiles:update(point, 10)
    assert(tiles.pending and count(tiles.pending) == 81)
    tiles:release()
    for _, kind in pairs(live) do assert(kind ~= "tile") end
end

local function models()
    local world = Placements.new(48, function() return 0 end)
    local panel = {x = 0, y = 1, z = 0, w = 1, h = 2, d = 0.1}
    local shape = {levels = {{}, {}, {}}, file = "test", colliders = {panel}, range = 90, bounds = panel}
    world.library.test = shape
    local first = world:place("test", {})
    local door = world:door(first, 1)
    world:place("test", {x = 1})
    world:place("test", {z = -112})
    local objects = Objects.new(world)
    local renderer, camera = {}, {eye = {x = 0, z = 0}, yaw = 0}
    local batches, instances, last, stream, x
    function renderer:objects(asset, level, values)
        assert(live[asset] and #values > 0 and #values % 5 == 0)
        batches, instances, last, stream = batches + 1, instances + #values / 5, level, values
        x = values[1]
    end
    local function draw(z, shadow)
        camera.eye.z = z
        objects:update(camera.eye)
        batches, instances, last = 0, 0, nil
        objects:draw(renderer, camera, shadow)
        return last
    end
    assert(draw(15) == 0 and instances == 2 and batches == 1)
    local buffer = stream
    first.x, first.cx = -1, -1
    assert(draw(15) == 0 and x == -1 and door.x == 0)
    assert(draw(19, 40) == 1 and draw(17) == 0 and stream == buffer)
    camera.reflected = true
    assert(draw(17) == 1)
    camera.reflected = false
    assert(draw(17) == 0)
    assert(draw(19) == 1 and draw(17) == 1 and draw(15) == 0)
    assert(draw(63) == 2 and draw(58) == 2 and draw(55) == 1 and draw(60) == 1 and draw(63) == 2)
    assert(draw(89) == 2 and instances == 2)
    draw(94)
    assert(instances == 2)
    draw(97)
    assert(instances == 0)
    objects:setQuality(1, 1)
    assert(draw(15) == 1 and instances == 2)
    objects:setQuality(3, 3)
    draw(0)
    assert(instances == 3 and batches == 2 and first.range == 90)
    objects.hidden = first
    draw(0)
    assert(instances == 2)
    objects.preview = world:group({x = 0, z = 0}):preview("test", {z = 200})
    draw(0)
    assert(instances == 3)
    objects:replace(world, true)
    assert(not next(objects.cache) and not objects.hidden and not objects.preview)
end

-- Look ahead without changing real camera LODs, even on a reversal or an interrupted release.
local function prediction()
    local world = Placements.new(48, function() return 0 end)
    local box = {x = 0, y = 1, z = 0, w = 1, h = 2, d = 0.1}
    for _, name in ipairs({"front", "rear"}) do
        world.library[name] = {levels = {{}, {}, {}}, file = name, colliders = {}, range = 90, bounds = box}
    end
    world:place("front", {x = 36})
    world:place("front", {x = 37})
    world:place("rear", {x = -36})
    local objects, front = Objects.new(world), world.library.front
    local function move(x) objects:update({x = x, z = 0}, true) end
    local steps = 0
    clock.now = function() return time end
    StaticModel.new = function(path)
        local asset = mesh(path)
        function asset:prepare(level, incremental)
            assert(live[self] == "front" and level == 0 and incremental)
            time, steps = time + 0.001, steps + 1
            return steps == 2
        end
        return asset
    end
    move(0)
    assert(#objects.queue == 0)
    move(8)
    assert(#objects.queue == 1 and not next(objects.levels))
    objects:prepare(time)
    assert(not next(objects.cache))
    objects:prepare(time + 1)
    assert(steps == 1 and #objects.queue == 1)
    move(0)
    assert(#objects.queue == 1 and objects.queue[1].shape == world.library.rear)
    move(8)
    objects:prepare(time + 1)
    local model = objects.cache[front].model
    assert(steps == 2 and #objects.queue == 0 and not next(objects.levels))
    move(16)
    assert(#objects.queue == 0)
    move(600)
    objects:prepare(time)
    assert(live[model] and #objects.retired == 1)
    move(8)
    objects:prepare(time + 1)
    assert(live[model] and #objects.retired == 0)
    move(600)
    objects:prepare(time + 1)
    assert(not live[model] and not next(objects.cache))
    move(0)
    move(8)
    objects:setQuality(3, 3)
    assert(#objects.queue == 0)

    -- A lamp may see a new model before the driver does. Stage only its file outside the padded list.
    local nextWorld = Placements.new(48, function() return 0 end)
    nextWorld.library.front = front
    nextWorld:place("front", {x = 130})
    objects = Objects.new(nextWorld)
    move(0)
    move(8)
    assert(#objects.nearby == 0 and #objects.queue == 1 and not objects.queue[1].level)
    objects:prepare(time + 1)
    assert(steps == 2 and objects.cache[front].model)
    objects:replace(nextWorld, true)
    assert(not next(objects.cache))
end

-- Only a fully published set of cells can be reused. A pending neighbourhood still lights the visible one.
local function fixtures()
    local Scene = require("engine.client.scene")
    local renderer, tiles = {}, {loaded = {}}
    local calls, saved, reused = 0, 0, 0
    function renderer:saveFixtures() saved = saved + 1 end
    function renderer:useFixtures() reused = reused + 1 end
    local scenery = {fixedLights = true, lights = function(_, loaded)
        calls = calls + 1
        assert(loaded == tiles.loaded)
    end}
    local scene = setmetatable({tiles = tiles, style = {scenery = scenery}, renderer = renderer}, Scene)
    local night = {lamps = 1}
    scene:lights(night)
    scene:lights(night)
    assert(calls == 2 and saved == 0 and reused == 0)
    tiles.synchronized = true
    scene:lights(night)
    tiles.pending = {}
    scene:lights(night)
    assert(calls == 3 and saved == 1 and reused == 1)
    tiles.loaded = tiles.pending
    scene:lights(night)
    scene:lights({lamps = 0})
    scene:lights({lamps = 0})
    assert(calls == 5 and saved == 3 and reused == 2)
    scenery.fixedLights = false
    scene:lights({lamps = 0})
    assert(calls == 6 and saved == 3 and reused == 2)
end

streaming()
require("tests.mesh_cache")(mesh, live)
require("tests.stream_stages")(mesh, live)
TerrainBatch = batch
models()
prediction()
fixtures()
require("tests.object_groups")
clock, Geometry, StaticModel, Ground.patch = oldClock, geometry, model, patch
