local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")

-- Change the real depth, reflection and light buffers without unloading the world.
return function(client, game)
    Scenes.resize(1280, 800)
    local output = arg[3] or "build/grafikprofile"
    assert(os.ensureDirectory(output))
    local me = Scenes.start(client, game)
    local scene, now = client.scene, 0
    local actors = {}
    local x, z = 2, 12
    local y = client.world:height(x, z)
    local cam = {eye = {x = x, y = y+2.6, z = z}, target = {x = x-10, y = y+1, z = z-1}, yaw = 4.81}
    me.x, me.z = x, z
    client.world.environment = Scenes.climate(game, {hour = 17.5, sky = "rain"})
    local function draw()
        scene:update(me, actors, now)
        scene:render(me, actors, cam, now)
        window.finish()
        assert(window.syncGPU())
        now = now + 1/60
    end
    for i, level in ipairs({2, 4, 1, 3, 4, 2}) do
        local values = Options.read()
        Presets.apply(values, level)
        if i == 5 then
            values.focus, values.motion, values.transition = 5, 5, 5
            values.fov, values.limit, values.textures = 9, 8, 5
        end
        local graphics = Options.graphics(Options.read(Options.pack(values)))
        local begin = clock.now()
        scene:configure(graphics)
        draw()
        local first, frames = clock.now() - begin, 1
        while scene.horizon.required or scene.tiles.pending or #scene.tiles.queue > 0 do
            draw()
            frames = frames + 1
            assert(frames < 900, "Streaming did not settle")
        end
        assert(scene.shadows.resolution == level * 1024 and scene.shadows.layers[2].sun)
        assert(scene.horizon.range == graphics.range and scene.tiles.detail == level)
        assert((scene.horizon.farPlane ~= nil) == (level == 4))
        local elapsed = clock.now() - begin
        for _ = 1, 6 do draw() end
        scene:render(me, actors, cam, now)
        assert(window.screenshot(("%s/wetter-%d-%d.png"):format(output, i, level)))
        window.finish()
        print(("profile=%d first_ms=%.1f settled_ms=%.1f frames=%d"):format(level, first*1000, elapsed*1000, frames))
        io.flush()
    end
    print("PASS profiles")
end
