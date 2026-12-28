local Atlas = require("games.linden.island.atlas")
local Templates = require("games.linden.editor.templates")
local Objects = require("tests.bench_objects")
local frames, warmup, dt = 160, 8, 1 / 60

local function display()
    window.limit(0)
    local w, h = window.size()
    local pw, ph = window.renderSize()
    window.resize(math.floor(w * 1280 / pw + 0.5), math.floor(h * 800 / ph + 0.5))
    window.begin()
    window.finish()
    assert(window.syncGPU(), "glFinish is required for GPU timing")
    w, h = window.size()
    pw, ph = window.renderSize()
    print(("benchmark=config version=1 width=%d height=%d pixel_width=%d pixel_height=%d " ..
           "warmup_frames=%d fps_limit=0 sync=glFinish step_hz=60 glb_scope=color_per_frame")
          :format(w, h, pw, ph, warmup))
end

local function report(name, setup, crossings, render, update, glb)
    table.sort(render)
    table.sort(update)
    local mid, p95 = frames / 2, math.ceil(frames * 0.95)
    local median = (render[mid] + render[mid + 1]) / 2
    print(("benchmark=run case=%s frames=%d tile_crossings=%d setup_ms=%.2f " ..
           "frame_median_ms=%.2f frame_p95_ms=%.2f frame_max_ms=%.2f scene_p95_ms=%.2f scene_max_ms=%.2f " ..
           "glb_instances_avg=%.2f glb_batches_avg=%.2f glb_triangles_avg=%.2f " ..
           "glb_lod0_avg=%.2f glb_lod1_avg=%.2f glb_lod2_avg=%.2f")
          :format(name, frames, crossings, setup, median, render[p95], render[frames], update[p95],
                  update[frames], glb.instances / frames, glb.batches / frames, glb.triangles / frames,
                  glb.lod[1] / frames, glb.lod[2] / frames, glb.lod[3] / frames))
    io.flush()
end

local function run(client, name, x, z, chairs)
    local scene, camera, players = client.scene, client.camera, client.session.players
    local me = players[1]
    me.x, me.z, me.yaw, me.speed = x, z, 0, chairs and 0 or 5.8
    camera.first, camera.yaw, camera.pitch, camera.lastX = false, 0, 0.1, nil
    local restore = chairs and Objects.stage(client, Atlas.targets.B06, chairs)
    client.actors:update(players, 1)
    local actors = client.actors.visible

    -- Area setup includes a full tile update plus the first rendered frame and GPU upload.
    local start = clock.now()
    scene:update(actors[1], actors, 0, true)
    client:render(0)
    assert(window.syncGPU())
    local setup = (clock.now() - start) * 1000
    for i = 1, warmup do
        client:render(i * dt)
        window.syncGPU()
    end

    local render, update = {}, {}
    local original, finish = scene.update, Objects.measure(scene)
    function scene:update(...)
        local before = clock.now()
        local stream = original(self, ...)
        update[#update + 1] = (clock.now() - before) * 1000
        return stream
    end
    for i = 1, frames do
        me.z = z - i * dt * me.speed
        local before = clock.now()
        client.actors:update(players, dt)
        client:render((i + warmup) * dt)
        window.syncGPU()
        render[i] = (clock.now() - before) * 1000
    end
    scene.update = original
    local totals = finish()
    local grid = client.world.grid
    local crossings = math.abs(grid:index(z) - grid:index(actors[1].z))
    if restore then
        restore()
        assert(totals.instances == frames * (chairs + 10), "Stress placements were culled")
    end
    report(name, setup, crossings, render, update, totals)
end

return function(client, game)
    display()
    local me = game.spawn(1, "Benchmark")
    me.state.look = Templates.codes[5]
    client.session = {players = {me}, id = 1, count = 1}
    run(client, "city", -108, 80)
    run(client, "pass", -920, Atlas.targets.pass.z)
    local lake, stage = Atlas.targets.see, Atlas.targets.B06
    run(client, "seehaus", lake.x, lake.z)
    run(client, "chairs100", stage.x, stage.z, 100)
    run(client, "chairs500", stage.x, stage.z, 500)
end
