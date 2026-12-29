local Scenes = require("tests.render_scenes")
local film = require("tests.film")
local Look = require("games.linden.character.look")
local Templates = require("games.linden.editor.templates")
local Options = require("games.linden.settings.options")

-- A guest faces the player at conversational distance under four fixed skies.
return function(client, game)
    Scenes.resize(1600, 1000)
    local opts = Options.read()
    opts.range, opts.detail, opts.rays = 3, 3, 3
    client.scene:configure(film(opts))
    Scenes.start(client, game)
    for _, scene in ipairs(Scenes.list) do
        if scene.name:find("^kai%-") and scene.name ~= "kai-nachtregen" and scene.name:find(arg[3] or "", 1, true) then
            local sample = {x = scene.x, z = scene.z, yaw = scene.yaw, pitch = 0.035,
                hour = scene.hour, sky = scene.sky, first = true, guests = 1}
            for body = 1, 2 do
                Scenes.enter(client, game, sample)
                local guest = client.session.players[2]
                guest.x = sample.x + math.sin(sample.yaw) * 0.73
                guest.z = sample.z - math.cos(sample.yaw) * 0.73
                guest.yaw = math.pi - sample.yaw + (body == 1 and -0.3 or 0.32)
                local look = Look.decode(Templates.codes[body + 4])
                look.body, look.glasses, look.hair = body, body + 2, body == 1 and 44 or 58
                look.color, look.height = body == 1 and 2 or 5, body == 1 and 5 or 7
                guest.state.look = Look.encode(look)
                client.actors:update(client.session.players, 1)
                Scenes.settle(client)
                local file = "build/optik-" .. scene.name .. "-" .. body .. ".png"
                client:render(0, file)
                print("PASS", file)
            end
        end
    end
end
