local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Levels = require("games.linden.levels")
local Lookout = require("games.linden.island.lookout")
local bridge = require("games.linden.places.stories.sites").bogen

-- Reproduce the same patch of forest, city skyline and tower rail in every quality profile.
local function views(world)
    local tower = assert(Lookout.locate(-2041, -3388))
    local top = tower.y + Lookout.pitch(tower) * 2 + 1.65
    local deck = Levels.view(world, 1):height(bridge.x, bridge.z+8.9) + 1.65
    return {
        {"turm", tower.x+1.79, top, tower.z+2.27, 2.64, .11, "clouds"},
        {"turm-sonne", tower.x+1.79, top, tower.z+2.27, 2.64, .11, "sun"},
        {"turm-westen", tower.x-2, top, tower.z+2.22, 3.69, .1, "sun"},
        {"turm-nebel", tower.x+1.79, top, tower.z+2.27, 2.64, .11, "fog"},
        {"panorama", bridge.x, deck, bridge.z+8.9, 3.34, .115, "sun"},
        {"ostkamm", bridge.x, deck, bridge.z+8.9, 2.57, .15, "clouds"},
        {"wald", -2894, world:height(-2894, -2680)+42, -2680, .66, .05, "sun"},
        {"tal", -2210, world:height(-2210, -2970)+35, -2970, 0.32, .03, "sun"},
        {"hafen", -55, 87, 510, .04, .21, "sun"},
        {"hafen-regen", -55, 87, 510, .04, .21, "rain"},
    }
end

local function camera(view)
    local _, x, y, z, az, dip = unpack(view)
    local eye = {x = x, y = y, z = z}
    local target = {x = x + math.sin(az)*50, y = y - 50*math.tan(dip), z = z - math.cos(az)*50}
    return {eye = eye, target = target, yaw = az}
end

return function(client, game)
    local output = arg[3] or "build/fernsicht"
    assert(os.ensureDirectory(output))
    Scenes.resize(1920, 1200)
    local me = Scenes.start(client, game)
    local scene, world = client.scene, client.world
    local level = tonumber(arg[4]) or 4
    local values = Options.read()
    Presets.apply(values, level)
    if arg[6] == "focus" then values.focus = 5 end
    local graphics = Options.graphics(values)
    scene:configure(graphics)
    local actors, count = {}, 0
    for _, view in ipairs(views(world)) do
        if not arg[5] or view[1] == arg[5] then
            local cam = camera(view)
            me.x, me.z = cam.eye.x, cam.eye.z
            world.environment = Scenes.climate(game, {hour = 13, sky = view[7]})
            local start = clock.now()
            scene:update(me, actors, 1, true)
            local build = clock.now() - start
            assert(not scene.horizon.required and #scene.tiles.queue == 0)
            local patches, bytes = 0, 0
            for _, p in pairs(scene.horizon.patches) do patches, bytes = patches + 1, bytes + p.mesh:bytes() end
            local ms = {}
            for i = 1, 36 do
                local before = clock.now()
                scene:render(me, actors, cam, 1 + i/60)
                if i == 36 then assert(window.screenshot(output .. "/" .. view[1] .. ".png")) end
                window.finish()
                assert(window.syncGPU())
                if i > 10 and i < 36 then ms[#ms+1] = (clock.now()-before)*1000 end
            end
            table.sort(ms)
            print(("view=%s level=%d alt=%.1f patches=%d horizon=%.1fMiB load=%.0f frame=%.2f p95=%.2f"):format(
                view[1], level, cam.eye.y, patches, bytes/1048576, build*1000, ms[13], ms[24]))
            io.flush()
            count = count + 1
        end
    end
    assert(count > 0)
    print(("PASS panorama | %d views, %.1f km"):format(count, scene.sight/1000))
end
