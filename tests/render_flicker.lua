-- With a scene name, export raw frames. Measure four interiors by default or every camera with "all". An hour and "schnee" may follow.
local Scenes = require("tests.render_scenes")
local Changes = require("tests.surface_changes")
local film = require("tests.film")
local Flicker = {}

-- Use the same walkable positions as the building tours, in metres from the front wall.
local function room(id, x,z, tx,tz, name)
    local p = require("games.linden.island.atlas").targets[id].origin
    local yaw = math.rad(p.yaw or 0)
    local c, s = math.cos(yaw), math.sin(yaw)
    return {name = name or id, x = p.x+c*x+s*z, z = p.z-s*x+c*z, yaw = math.atan2(tx-x, z-tz)-yaw}
end

Flicker.list = {
    {name = "cafe", x = -2.1, z = -2.6, yaw = 0.5},
    {name = "salon", x = -24, z = 33.4, yaw = math.pi},
    {name = "baudi", x = -243, z = -30, yaw = 0.15},
    {name = "wache", x = 143, z = -62, yaw = 0.35},
    {name = "laden", x = 88, z = -2.4, yaw = 0.2},
    {name = "mode", x = 24, z = 34, yaw = math.pi - 0.2},
    {name = "restaurant", x = 18, z = -56, yaw = -0.3},
    {name = "klinik", x = -140, z = -125, yaw = 0.3},
    {name = "autohaus", x = 252, z = -8, yaw = 0.2},
    {name = "motel", x = 3122.6, z = -2120, yaw = 0.3},
    {name = "kneipe", x = -3551, z = -714, yaw = 0.2},
    {name = "stich", x = -3523.96, z = -713.03, yaw = -0.31},
    {name = "mohn", x = 525.04, z = 3486.03, yaw = math.pi + 0.31},
    room("lichtflut", -6.35,-8.97, -8.64,-12.56),
    room("speicher", -3.61,-8.91, -5.2,-12.21),
    room("deichhaus", 0.22,-4.728, 4.325,-2.45),
    room("kuestenvilla", -0.27,-4.28, 6.74,-8.55),
    room("moewenhof", 5.544,-3.628, 4.091,-0.648),
    room("lotsenreihe", -0.24,-2.78, -3.15,-4.874),
    room("zwillingshaus", -1.374,-1.631, -7.029,-5.414),
    room("gaengeviertel", -6.74,-24.38, -11.23,-22.54),
    room("gaengeviertel", -17.769,-22.399, -19.597,-24.36, "seilerei"),
    room("gaengeviertel", 18.89,-25.67, 20.813,-21.955, "blechwerk"),
    {name = "rook-glas", x = 337, z = 11782, yaw = 0.38},
    {name = "morrow-glas", x = 383, z = 11769.7, yaw = -2.79},
    {name = "cutler-glas", x = 429.7, z = 11774.8, yaw = 1.03},
    {name = "kai", x = 2, z = 12, yaw = 4.83, outdoor = true},
    {name = "strasse", x = -108, z = 80, yaw = 0, outdoor = true},
    {name = "forst", x = -2894, z = -2680, yaw = 0.44, outdoor = true},
    {name = "pass", x = -914, z = -4001, yaw = 0.13, outdoor = true},
    {name = "wache-55m", x = 143, z = -4, yaw = 0, outdoor = true},
    {name = "wache-90m", x = 143, z = 31, yaw = 0, outdoor = true},
    {name = "baudi-80m", x = -243, z = 54, yaw = 0, outdoor = true},
    {name = "mode-60m", x = 24, z = -29, yaw = math.pi, outdoor = true},
    {name = "stadt-300m", x = 330, z = 330, yaw = -0.78, outdoor = true},
    {name = "dorf", x = 700, z = -1400, yaw = -0.45, outdoor = true},
    {name = "bauschild", x = 568, z = 3332, yaw = math.pi, outdoor = true},
    {name = "bauschild-stadt", x = -243, z = 26, yaw = 0, outdoor = true},
}

local function shoot(client, scene, series, frame, time)
    client:render(time, ("build/flimmern-%s-%s-%02d.raw"):format(scene.name, series, frame))
end

-- Move by a quarter of a millimetre in all. Steady surfaces keep their colour, competing ones trade places.
local function nudge(client, me, scene, probe)
    for i = 0, 7 do
        me.x, me.z = scene.x + 0.000028 * i, scene.z + 0.000022 * i
        client.actors:update(client.session.players, 1)
        if probe then probe(client) else shoot(client, scene, "schritt", i, 0) end
    end
    me.x, me.z = scene.x, scene.z
    client.actors:update(client.session.players, 1)
end

-- Turn within a single pixel. Badly filtered patterns change with every fraction of it.
local function jitter(client, scene)
    local pixel = 2 * math.tan(math.rad(29)) / 1000
    for i = 0, 7 do
        client.camera.yaw = scene.yaw + pixel * (i / 8 - 0.5)
        client.camera.pitch = scene.pitch + pixel * ((i * 3 % 8) / 8 - 0.5)
        shoot(client, scene, "pixel", i, 0)
    end
    client.camera.yaw, client.camera.pitch = scene.yaw, scene.pitch
end

-- Stand still while the sun moves on.
local function wait(client, game, scene)
    for i = 0, 7 do
        client.world.environment = Scenes.climate(game, scene, scene.hour + i * 0.25 / 150)
        shoot(client, scene, "zeit", i, i * 0.25)
    end
    client.world.environment = Scenes.climate(game, scene)
end

-- Let the player walk three metres while the camera stays. Only light, shadows and details may change.
local function walk(client, me, scene)
    Scenes.resize(800, 500)
    client:render(0)
    local camera, actors = client.camera, client.actors
    for i = 0, 119 do
        me.x, me.z = scene.x + math.sin(scene.yaw) * 0.025 * i, scene.z - math.cos(scene.yaw) * 0.025 * i
        actors:update(client.session.players, 1)
        client.scene:update(actors.visible[1], actors.visible, 0)
        client.scene:render(actors.visible[1], actors.visible, camera, 0)
        assert(window.screenshot(("build/flimmern-%s-gang-%03d.raw"):format(scene.name, i)))
        window.finish()
    end
    Scenes.resize(1600, 1000)
end

local interiors = {salon = true, baudi = true, wache = true, mode = true}

-- A moving edge may cross a pixel once. Repeated high-contrast changes at the same
-- pixel in a submillimetre walk instead point to competing surfaces.
local function probe(scene)
    local file = "build/surface-" .. scene.name .. "-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local width, height = window.renderSize()
    local changes = Changes.new(width, height)
    local function capture(client)
        client:render(0, file)
        local stream = assert(io.open(file, "rb"))
        local pixels = stream:read("*a")
        stream:close()
        assert(os.remove(file))
        changes:sample(pixels)
    end
    local function check()
        local repeated = changes:count()
        print(("Flicker %s: %d unstable pixels, peak %d"):format(scene.name, repeated, changes.peak))
        assert(changes.peak > 0, "No visible camera movement in " .. scene.name)
        assert(repeated < width * height / 10000, "Unstable surfaces in " .. scene.name)
    end
    return capture, check
end

function Flicker.run(client, game)
    Scenes.resize(1600, 1000)
    local me = Scenes.start(client, game)
    client.scene:configure(film())
    local found, all = false, arg[3] == "all"
    for _, scene in ipairs(Flicker.list) do
        if all or scene.name == arg[3] or not arg[3] and interiors[scene.name] then
            found = true
            scene.pitch, scene.hour, scene.sky = 0.1, tonumber(arg[4] or 14), "sun"
            scene.snow = arg[5] == "schnee" and 1 or nil
            scene.first = not scene.outdoor
            Scenes.enter(client, game, scene)
            Scenes.settle(client)
            if arg[3] and not all then
                nudge(client, me, scene)
                jitter(client, scene)
                wait(client, game, scene)
                Scenes.settle(client)
                walk(client, me, scene)
            else
                local capture, check = probe(scene)
                nudge(client, me, scene, capture)
                check()
            end
        end
    end
    assert(found, "Unknown flicker scene")
end

return Flicker
