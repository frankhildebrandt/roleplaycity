-- With a scene name, export raw frames. Measure four interiors by default or every camera with "all".
local Scenes = require("tests.render_scenes")
local Flicker = {}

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
    local previous, counts, repeated = nil, {}, 0
    local function capture(client)
        client:render(0, file)
        local stream = assert(io.open(file, "rb"))
        local pixels = stream:read("*a")
        stream:close()
        assert(os.remove(file))
        local width, height = window.renderSize()
        assert(#pixels == 4 * width * height)
        if previous then
            for i = 1, #pixels, 4 do
                local r, g, b = pixels:byte(i, i + 2)
                local x, y, z = previous:byte(i, i + 2)
                if math.max(math.abs(r-x), math.abs(g-y), math.abs(b-z)) > 40 then
                    counts[i] = (counts[i] or 0) + 1
                    if counts[i] == 3 then repeated = repeated + 1 end
                end
            end
        end
        previous = pixels
    end
    local function check()
        print(("Flicker %s: %d unstable pixels"):format(scene.name, repeated))
        assert(next(counts), "No visible camera movement in " .. scene.name)
        assert(repeated < #previous / 40000, "Unstable surfaces in " .. scene.name)
    end
    return capture, check
end

function Flicker.run(client, game)
    Scenes.resize(1600, 1000)
    local me = Scenes.start(client, game)
    local found, all = false, arg[3] == "all"
    for _, scene in ipairs(Flicker.list) do
        if all or scene.name == arg[3] or not arg[3] and interiors[scene.name] then
            found = true
            scene.pitch, scene.hour, scene.sky = 0.1, tonumber(arg[4] or 14), "sun"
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
