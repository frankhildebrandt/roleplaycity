local Weather = require("games.linden.environment.weather")
local Schedule = require("games.linden.environment.config")

-- Record the two draws at the street-facing dial using the actual streamed model.
local function checkHands(client)
    local angles, probe = {}, {}
    local site = client.world.objects.polizeiSites[1]
    function probe:draw(mesh, x, y, z, yaw, pitch, roll)
        if math.abs(x - site.x) < 0.001 and z > site.z then angles[#angles+1] = roll end
    end
    local scene = client.scene
    scene.fixtures:draw(probe, client.camera, scene.objects, client.world.environment)
    assert(#angles == 2 and math.abs(angles[1] + 4.75 * math.pi / 6) < 1e-5)
    assert(math.abs(angles[2] + 1.5 * math.pi) < 1e-5)
end

-- Keep the same camera and weather seed between captures for a repeatable lighting check.
return function(client, game)
    window.limit(0)
    local w, h = window.size()
    local pw, ph = window.renderSize()
    window.resize(math.floor(1280 * w / pw), math.floor(840 * h / ph))
    local actor, weather = game.spawn(1, "Frank"), Weather.new(Schedule.weather)
    client.session = {players = {actor}, id = 1, count = 1, inbox = game.inbox.new(), action = function() end}

    local function capture(name, hour, kind, elapsed)
        weather:set(kind, 0, 0)
        local climate = game.environment.preview(hour, elapsed or 12, weather:read(1))
        client.world.environment = climate
        client.actors:update({actor}, 1)
        client:render(1, "build/wetter-" .. name .. ".png")
        print("PASS", name, os.date("!%H:%M", math.floor(climate.stamp)), kind)
    end

    capture("kai", 17, "sun")
    actor.x, actor.z, actor.yaw = 2, 12, 1.45
    client.camera.yaw, client.camera.pitch = 4.83, 0.038
    capture("mittag", 12, "sun")
    capture("abend", 17, "sun")
    capture("daemmerung", 18.25, "sun")
    capture("wolken", 17, "clouds")
    capture("regen", 17, "rain")
    capture("regen-nacht", 22, "rain", 14)
    capture("nacht", 22, "sun")
    assert(game.action(client.world, actor, {actor}, "travel:pass"))
    capture("pass", 9, "sun")
    capture("nebel", 9, "fog")
    capture("sterne", 23, "sun")
    assert(game.action(client.world, actor, {actor}, "travel:shop"))
    capture("laden", 22, "rain")
    actor.x, actor.z = 90, -2
    client.camera.yaw, client.camera.pitch, client.camera.first = 3.55, 0.14, true
    capture("innen", 16, "rain")
    client:action("phone")
    capture("uhr", 23.25, "clouds")
    assert(client.hud.frame.time == "23:15")
    assert(game.action(client.world, actor, {actor}, "travel:stadt"))
    client.camera.lastX, client.camera.lastZ = actor.x, actor.z
    client.camera.yaw, client.camera.pitch = 0.17, -0.4
    capture("fassadenuhr", 16.75, "sun")
    assert(client.hud.frame.time == "16:45")
    checkHands(client)
    client:action("tablet")
    capture("tablet", 0.25, "fog")
    assert(client.hud.frame.time == "00:15" and not client.hud.frame.phone)
end
