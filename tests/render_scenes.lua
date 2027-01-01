local Templates = require("games.linden.editor.templates")
local Weather = require("games.linden.environment.weather")
local Schedule = require("games.linden.environment.config")
local Cells = require("games.linden.environment.cells")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local film = require("tests.film")
local Scenes = {}

-- Place, camera, clock and weather are fixed, so two builds can be compared image by image.
Scenes.list = {
    {name = "kai-mittag", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 12, sky = "sun"},
    {name = "kai-abend", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 17.4, sky = "sun"},
    {name = "kai-regen", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 15, sky = "rain"},
    {name = "kai-nacht", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 22, sky = "sun"},
    {name = "kai-nachtregen", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 22, sky = "rain"},
    {name = "kanal", x = 9, z = 14.6, yaw = 1.9, pitch = 0.12, hour = 10, sky = "sun"},
    {name = "markt", x = -5, z = -52, yaw = -0.1, pitch = 0.02, hour = 11, sky = "sun"},
    {name = "stadt", x = -108, z = 80, yaw = 0, pitch = 0.1, hour = 16, sky = "sun"},
    {name = "stadt-wolken", x = -108, z = 80, yaw = 0, pitch = 0.1, hour = 14, sky = "clouds"},
    {name = "wohnviertel", x = -255, z = 72, yaw = 2.4, pitch = 0.05, hour = 9, sky = "sun"},
    {name = "pass", x = -914, z = -4001, yaw = 0.13, pitch = 0.05, hour = 9, sky = "sun"},
    {name = "nebel", x = -914, z = -4001, yaw = 0.13, pitch = 0.05, hour = 8, sky = "fog"},
    {name = "gipfel", x = -2066, z = -3429, yaw = 2.17, pitch = 0.02, hour = 16.5, sky = "sun"},
    {name = "forst", x = -2894, z = -2680, yaw = 0.44, pitch = 0.01, hour = 13, sky = "sun"},
    {name = "see", x = 1303, z = -2386, yaw = 0.06, pitch = 0.04, hour = 10, sky = "sun"},
    {name = "muehle", x = 686, z = -1510, yaw = 0.23, pitch = -0.08, hour = 18.3, sky = "sun"},
    {name = "strand", x = 3233, z = -2084, yaw = 1.23, pitch = 0.04, hour = 7.2, sky = "sun"},
    {name = "marsch", x = 864, z = 1606, yaw = -0.6, pitch = 0.03, hour = 15, sky = "clouds"},
    {name = "hafen", x = 426, z = 3574, yaw = 2.56, pitch = 0.03, hour = 12, sky = "sun"},
    {name = "cafe", x = -2.1, z = -2.6, yaw = 0.5, pitch = 0.1, hour = 13, sky = "sun", first = true},
    {name = "laden-nacht", x = 90, z = -2, yaw = 3.55, pitch = 0.14, hour = 21, sky = "rain", first = true},
    {name = "strasse-nacht", x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 22, sky = "sun"},
    {name = "strasse-nachtregen", x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 22, sky = "rain"},
    {name = "salon-nacht", x = -24, z = 33.4, yaw = math.pi, pitch = 0.08, hour = 22, sky = "sun", first = true},
    {name = "salon-aussen", x = -24, z = 19, yaw = math.pi, pitch = 0.03, hour = 22, sky = "sun"},
    {name = "baudi-aussen", x = -243, z = -2, yaw = 0, pitch = 0.03, hour = 22, sky = "sun"},
    {name = "baudi-halle", x = -243, z = -30, yaw = 0.15, pitch = 0.05, hour = 22, sky = "sun", first = true},
    {name = "wache-nacht", x = 143, z = -41, yaw = 0, pitch = 0.03, hour = 22, sky = "sun"},
    {name = "personen-nacht", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 22, sky = "sun", guests = 6},
    {name = "cafe-abend", x = -2.1, z = -2.6, yaw = 0.5, pitch = 0.1, hour = 21, sky = "sun", first = true, guests = 4},
    {name = "salon-gaeste", x = -24, z = 33.4, yaw = math.pi, pitch = 0.08, hour = 22, sky = "sun", first = true, guests = 4},
    {name = "laterne-gaeste", x = -114.6, z = 39.5, yaw = 0, pitch = 0.12, hour = 22, sky = "sun", guests = 6,
     car = {x = -110.9, z = 31, yaw = 0}},
    {name = "laterne-menge", x = -114.6, z = 42, yaw = 0, pitch = 0.12, hour = 22, sky = "sun", guests = 127, crowd = true},
    {name = "klint-gaeste", x = 405, z = 11779.5, yaw = 4.7, pitch = 0.12, hour = 22, sky = "sun", guests = 6},
    {name = "klint-betonwand", x = 512, z = 11948, yaw = math.pi / 2, pitch = 0, hour = 14, sky = "sun"},
    {name = "klint-strand", x = 884, z = 12984, yaw = math.pi, pitch = 0.06, hour = 13, sky = "sun"},
    {name = "klint-strand-nacht", x = 890, z = 13014, yaw = -0.25, pitch = 0.02, hour = 22, sky = "sun"},
    {name = "neon-klub", x = -226, z = 11879, yaw = 0, pitch = 0.02, hour = 22, sky = "sun", guests = 2},
    {name = "neon-revue", x = -203, z = 11879, yaw = 0, pitch = 0.02, hour = 22, sky = "sun"},
    {name = "neon-regen", x = -186, z = 11873, yaw = 4.75, pitch = 0.05, hour = 22, sky = "rain"},
    {name = "neon-kaffee", x = 375, z = 11593, yaw = math.pi, pitch = 0, hour = 22, sky = "sun"},
    {name = "neon-autohaus", x = 552, z = 12070, yaw = math.pi, pitch = 0, hour = 22, sky = "sun"},
    {name = "stadt-fern", x = 330, z = 330, yaw = -0.78, pitch = 0.02, hour = 22, sky = "sun"},
    {name = "himmel-mittag", x = -914, z = -4001, yaw = 2.2, pitch = -0.42, hour = 13, sky = "sun", first = true},
    {name = "himmel-abend", x = -914, z = -4001, yaw = -1.3, pitch = -0.30, hour = 17.7, sky = "sun", first = true},
    {name = "himmel-wolken", x = -914, z = -4001, yaw = 2.2, pitch = -0.42, hour = 13, sky = "clouds", first = true},
    {name = "sterne", x = -914, z = -4001, yaw = 0.13, pitch = -0.15, hour = 23, sky = "sun"},
    {name = "milchstrasse", x = 1303, z = -2386, yaw = 0.4, pitch = -0.75, hour = 24, sky = "sun", phase = 0, first = true},
    {name = "leuchtturm-nacht", x = -952, z = -6490, yaw = -0.06, pitch = -0.16, hour = 22, sky = "sun"},
    {name = "leuchtturm-tag", x = -952, z = -6490, yaw = -0.06, pitch = -0.16, hour = 13, sky = "sun"},
    {name = "leuchtturm-nebel", x = -952, z = -6513, yaw = -0.06, pitch = -0.10, hour = 22, sky = "fog"},
    {name = "kai-nachtnebel", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 22, sky = "fog"},
    {name = "auto-nachtnebel", x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 22, sky = "fog",
     car = {x = -106.2, z = 44, yaw = math.pi + 0.12}},
    {name = "auto-nachtregen", x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 22, sky = "rain",
     car = {x = -109.6, z = 53, yaw = 0.06}},
    {name = "salon-tag", x = -24, z = 33.4, yaw = math.pi, pitch = 0.08, hour = 12, sky = "sun", first = true},
    {name = "salon-platz", x = -26.9, z = 36.6, yaw = 4.4, pitch = 0.2, hour = 12, sky = "sun", first = true},
    {name = "lack-tag", x = -108.9, z = 53.2, yaw = 0.2, pitch = 0.05, hour = 11, sky = "sun",
     car = {x = -106.6, z = 50, yaw = 0.05}, first = true},
    {name = "lack-nacht", x = -108.9, z = 53.2, yaw = 0.2, pitch = 0.05, hour = 22, sky = "sun",
     car = {x = -106.6, z = 50, yaw = 0.05}, first = true},
    {name = "ausstellung", x = 249, z = 8.5, yaw = 0.35, pitch = 0.05, hour = 11, sky = "sun", first = true},
    {name = "gully-tag", x = 25.2, z = 14.6, yaw = 0.78, pitch = 0.06, hour = 12, sky = "sun", first = true},
    {name = "gully-nacht", x = 25.2, z = 14.6, yaw = 0.78, pitch = 0.06, hour = 22, sky = "sun", first = true},
    {name = "gully-regen", x = 25.2, z = 14.6, yaw = 0.78, pitch = 0.06, hour = 22, sky = "rain", first = true},
    {name = "raeucherei", x = -3192, z = -700, yaw = math.pi, pitch = -0.2, hour = 16, sky = "sun", first = true},
    {name = "strand-regenbogen", x = 3233, z = -2084, yaw = 1.32, pitch = -0.12, hour = 17, sky = "sun", first = true,
     cells = {{kind = 1, born = -400, stop = 900, x = 4650, z = -2450, vx = 0.01, vz = 0, radius = 1000, power = 1}}},
    {name = "pass-gegenlicht", x = -917, z = -4001, yaw = 0.8, pitch = 0.09, hour = 7.3, sky = "sun"},
}

-- Size the hidden window in physical pixels, independent of the display scale.
function Scenes.resize(width, height)
    window.limit(0)
    window.minimum(200, 150)
    local w, h = window.size()
    local pw, ph = window.renderSize()
    window.resize(math.floor(width * w / pw + 0.5), math.floor(height * h / ph + 0.5))
    window.begin()
    window.finish()
end

function Scenes.start(client, game)
    local me = game.spawn(1, "Render")
    me.state.look = Templates.codes[5]
    client.session = {players = {me}, id = 1, count = 1, inbox = game.inbox.new(), action = function() end}
    return me
end

function Scenes.climate(game, scene, hour)
    local weather = Weather.new(Schedule.weather)
    weather:set(scene.sky, 0, 0)
    local climate = game.environment.preview(hour or scene.hour, 12, weather:read(1), scene.phase, scene.snow)
    climate.base, climate.cells = climate.weather, scene.cells
    climate.weather = Cells.at(climate, scene.x, scene.z)
    return climate
end

-- Place other people in rows ahead of the player, facing the camera at different angles. A crowd stands closer.
local function invite(client, game, scene)
    local players = client.session.players
    for i = #players, 2, -1 do players[i] = nil end
    for i = 1, scene.guests or 0 do
        local guest = game.spawn(i + 1, "Gast" .. i)
        local ahead, side = 2.6 + 1.9 * math.floor((i - 1) / 2), i % 2 == 0 and 1.1 or -1.2
        if scene.crowd then ahead, side = 2.6 + math.floor((i - 1) / 12), (i - 1) % 12 - 5.5 end
        guest.x = scene.x + math.sin(scene.yaw) * ahead + math.cos(scene.yaw) * side
        guest.z = scene.z - math.cos(scene.yaw) * ahead + math.sin(scene.yaw) * side
        guest.yaw = math.pi - scene.yaw + 0.5 * side
        guest.state.look = Templates.codes[(i - 1) % (#Templates.names - 1) + 2]
        players[i + 1] = guest
    end
    client.session.count = #players
end

-- An occupied car has its lights on. Other scenes leave it where it is parked.
local function drive(client, spot)
    local car = client.world.vehicles.list[1]
    Scenes.parked = Scenes.parked or {x = car.x, z = car.z, yaw = car.yaw}
    for key, value in pairs(spot or Scenes.parked) do car[key] = value end
    car.y, car.driver = client.world:height(car.x, car.z), spot and 1 or nil
end

function Scenes.enter(client, game, scene)
    invite(client, game, scene)
    drive(client, scene.car)
    local me, camera = client.session.players[1], client.camera
    me.x, me.z, me.yaw, me.speed = scene.x, scene.z, -scene.yaw, 0
    camera.lastX, camera.lastZ, camera.first = me.x, me.z, scene.first or false
    camera.yaw, camera.pitch, camera.approach = scene.yaw, scene.pitch, nil
    client.world.environment = Scenes.climate(game, scene)
    client.actors:update(client.session.players, 1)
    -- The weather of the previous scene must not stay on the figures.
    for _, actor in pairs(client.actors.visible) do actor.wetness = nil end
end

-- Lamps draw their surroundings one per frame. The previous renderer had nothing to wait for.
function Scenes.settle(client)
    for _ = 1, Renderer.beginLamp and 170 or 1 do client:render(0) end
end

-- check3d scenes [part of a name] [graphics level]
function Scenes.capture(client, game)
    local values = Options.read()
    if arg[4] then Presets.apply(values, tonumber(arg[4])) end
    Scenes.resize(1600, 1000)
    Scenes.start(client, game)
    client.scene:configure(film(values))
    for _, scene in ipairs(Scenes.list) do
        if not arg[3] or scene.name:find(arg[3], 1, true) then
            Scenes.enter(client, game, scene)
            Scenes.settle(client)
            for i = 0, 3 do client:render(i / 60, i == 3 and "build/szene-" .. scene.name .. ".png" or nil) end
            print("PASS", scene.name)
        end
    end
end

return Scenes
