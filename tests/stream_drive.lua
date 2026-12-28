local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
local Chassis = require("games.linden.vehicles.chassis")
local Ground = require("games.linden.scenery.ground")
local now, dt = clock.now, 1 / 60
local sizes = {klein = {1280, 800}, gross = {2560, 1600}}
local routes = {
    {name = "stadt", x = 192, z = 10.6, yaw = math.pi / 2, speed = 14, frames = 2220},
    {name = "forst", x = -2898.5, z = -2490, yaw = 0, speed = 18, frames = 1080},
}
local phases = {"frame", "cpu", "wait", "update", "render", "shadows", "finish", "tiles", "horizon",
                "cells", "tile", "patch", "upload", "objects", "prepare", "draw", "load", "batch",
                "acquire", "lights", "publish", "color", "geometry", "labels", "flush", "post"}
local counts = {"cells_n", "tile_n", "patch_n", "upload_n", "triangles", "load_n", "draw_load_n",
                "batch_n", "queue", "pending"}
local row
local profile = os.getenv("RPC_STREAM_PROFILE") == "1" and require("jit.profile")
local samples

-- Count VM states on a separate profiling run. No timing is inferred from unflushed GPU submissions.
local function sample(_, n, state)
    if row then samples[state] = (samples[state] or 0) + n end
end

-- Times are inclusive. Count native submissions separately, including lazy LOD and texture upload.
local function watch(t, key, name)
    local call, count = assert(t[key]), name .. "_n"
    rawset(t, key, function(...)
        if not row then return call(...) end
        local start = now()
        local loads = name == "draw" and (row.load_n or 0)
        local result = call(...)
        if loads then row.draw_load_n = (row.draw_load_n or 0) + (row.load_n or 0) - loads end
        row[name] = (row[name] or 0) + (now() - start) * 1000
        row[count] = (row[count] or 0) + 1
        return result
    end)
end

local function instrument(scene)
    watch(scene, "update", "update")
    watch(scene, "render", "render")
    watch(scene.shadows, "draw", "shadows")
    watch(window, "begin", "acquire")
    watch(window, "finish", "finish")
    watch(scene, "colorPass", "color")
    watch(scene, "scenery", "geometry")
    watch(scene.style.scenery, "lights", "lights")
    watch(scene.style.scenery, "labels", "labels")
    watch(scene.tiles, "update", "tiles")
    watch(scene.horizon, "update", "horizon")
    watch(scene.objects, "update", "objects")
    if scene.objects.prepare then watch(scene.objects, "prepare", "prepare") end
    watch(scene.objects, "draw", "draw")
    watch(scene.world.grid, "generate", "cells")
    watch(scene.style.scenery, "tile", "tile")
    watch(Ground, "patch", "patch")
    StaticModel = setmetatable({new = StaticModel.new}, {__index = StaticModel})
    watch(StaticModel, "new", "load")
    local renderer = getmetatable(scene.renderer).__index
    watch(renderer, "objects", "batch")
    watch(renderer, "illuminate", "publish")
    watch(renderer, "finish", "flush")
    watch(renderer, "endEffects", "post")
    local methods = getmetatable(Geometry.new()).__index
    local upload = methods.upload
    rawset(methods, "upload", function(g)
        if row then row.triangles = (row.triangles or 0) + g:triangles() end
        upload(g)
    end)
    watch(methods, "upload", "upload")
end

local function report(label, rows)
    for _, key in ipairs(phases) do
        local values, sum, a, b, c = {}, 0, 0, 0, 0
        for i, sample in ipairs(rows) do
            local v = sample[key] or 0
            values[i], sum = v, sum + v
            if v > 16.7 then a = a + 1 end
            if v > 33.3 then b = b + 1 end
            if v > 50 then c = c + 1 end
        end
        table.sort(values)
        local function p(q) return values[math.ceil(#values * q)] end
        io.write(("%s phase=%s ms_sum=%.2f p50=%.3f p95=%.3f p99=%.3f p999=%.3f max=%.3f "
            .. "gt16.7=%d gt33.3=%d gt50=%d\n"):format(label, key, sum, p(.5), p(.95), p(.99), p(.999), p(1), a, b, c))
    end
    io.write(label)
    for _, key in ipairs(counts) do
        local total = 0
        for _, sample in ipairs(rows) do total = total + (sample[key] or 0) end
        io.write((" %s=%d"):format(key, total))
    end
    if samples then
        local lua = (samples.N or 0) + (samples.I or 0)
        io.write((" lua_samples=%d c_samples=%d gc_samples=%d jit_samples=%d interval_ms=1")
            :format(lua, samples.C or 0, samples.G or 0, samples.J or 0))
    end
    io.write((" lua_heap_MiB=%.2f\n"):format(collectgarbage("count") / 1024))
    io.flush()
end

-- Write traces only between runs so disk latency never contributes to a measured frame.
local function trace(file, route, pass, rows)
    for i, r in ipairs(rows) do
        file:write(("%s,%d,%d,%.5f,%.5f"):format(route, pass, i, r.x, r.z))
        for _, key in ipairs(phases) do file:write((",%.6f"):format(r[key] or 0)) end
        for _, key in ipairs(counts) do file:write(",", r[key] or 0) end
        file:write("\n")
    end
    file:flush()
end

local function start(client, game, route)
    local car = client.world.vehicles.list[1]
    car.x, car.z, car.yaw, car.speed = route.x, route.z, route.yaw, route.speed
    car.steer, car.wheel, car.driver, car.y = 0, 0, 1, client.world:height(car.x, car.z)
    local me = Scenes.start(client, game)
    me.state.car, me.state.sitting, me.standing = 1, true, {x = car.x, z = car.z}
    me.x, me.z = Chassis.point(car, Chassis.seatX, Chassis.seatZ)
    me.yaw, client.camera.car = car.yaw, nil
    client.world.environment = Scenes.climate(game, {sky = "sun", hour = 12})
    client.actors:update(client.session.players, 1)
    Scenes.settle(client)
    assert(#client.scene.tiles.queue == 0 and not client.scene.horizon.required, "Starting view incomplete")
    assert(window.syncGPU())
    return me, car
end

-- Drive with the game's collision and speed limits. The simulated server step and reset stay outside timing.
local function measure(client, game, route, previous)
    local me, car = start(client, game, route)
    local rows, gas, sky = {}, {forward = 1}, {sky = "sun"}
    local tiles, horizon = client.scene.tiles, client.scene.horizon
    if profile then samples = {} end
    for i = 1, route.frames do
        local time = i * dt
        assert(client.world.vehicles:step(me, gas, dt) and car.speed > 0, "Drive blocked")
        if previous then assert(car.x == previous[i].x and car.z == previous[i].z, "Route changed") end
        client.world.environment = Scenes.climate(game, sky, 12 + time * 12 / 3600)
        row = {x = car.x, z = car.z}
        local begin = now()
        client.actors:update(client.session.players, dt)
        client:render(time)
        local submitted = now()
        assert(window.syncGPU())
        local ready = now()
        row.cpu, row.wait, row.frame = (submitted - begin)*1000, (ready - submitted)*1000, (ready - begin)*1000
        local eye = client.camera.eye
        row.eye = {x = eye.x, y = eye.y, z = eye.z}
        if previous then
            local a, b = row.eye, previous[i].eye
            assert((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2 < 1e-10, "Camera path changed")
        end
        row.queue = #tiles.queue + #horizon.queue
        row.pending = client.scene.objects.queue and #client.scene.objects.queue or 0
        rows[i], row = row, nil
    end
    return rows
end

-- check3d stream [alle|stadt|forst] [1..3] [klein|gross]. RPC_STREAM_CSV optionally records each frame.
return function(client, game)
    local pick, level = arg[3] or "alle", tonumber(arg[4] or 2)
    assert(pick == "alle" or pick == "stadt" or pick == "forst", "Unknown route")
    assert(level == 1 or level == 2 or level == 3, "Unknown quality")
    local size = assert(sizes[arg[5] or "klein"], "Unknown size")
    Scenes.resize(unpack(size))
    local options = Options.read()
    options.range, options.detail, options.rays = level, level, level
    client.scene:configure(Options.graphics(options))
    assert(not window.visible() and window.syncGPU(), "Requires a hidden window and GPU synchronization")
    local width, height = window.renderSize()
    local backend = window.backend and window.backend() or "gl"
    io.write(("stream backend=%s width=%d height=%d level=%d dt=1/60 sync=1\n"):format(backend, width, height, level))
    io.flush()
    instrument(client.scene)
    local path = os.getenv("RPC_STREAM_CSV")
    local file = path and assert(io.open(path, "w"))
    if file then file:write("route,pass,i,x,z,", table.concat(phases, ","), ",", table.concat(counts, ","), "\n") end
    if profile then profile.start("i1", sample) end
    for _, route in ipairs(routes) do
        if pick == "alle" or pick == route.name then
            local previous
            for pass = 1, 2 do
                local rows = measure(client, game, route, previous)
                report(("stream route=%s pass=%d frames=%d"):format(route.name, pass, #rows), rows)
                if file then trace(file, route.name, pass, rows) end
                if pass == 1 then
                    previous = {}
                    for i, r in ipairs(rows) do previous[i] = {x = r.x, z = r.z, eye = r.eye} end
                end
            end
        end
    end
    if file then file:close() end
    if profile then profile.stop() end
end
