-- check3d meadows [output folder] [scene] draws the dense grass where it matters, on the settings of the game.
local Scenes = require("tests.render_scenes")
local film = require("tests.film")
local scenes = {
    {name = "wiese", x = 686, z = -1510, yaw = 0.23, pitch = 0.08, hour = 13, sky = "sun"},
    {name = "wiese-abend", x = 686, z = -1510, yaw = 0.23, pitch = 0.08, hour = 18.3, sky = "sun"},
    {name = "wiese-schnee", x = 686, z = -1510, yaw = 0.23, pitch = 0.08, hour = 13, sky = "sun", snow = 0.4},
    {name = "marsch", x = 864, z = 1606, yaw = -0.6, pitch = 0.06, hour = 15, sky = "clouds"},
    {name = "garten", x = -255, z = 72, yaw = 2.4, pitch = 0.08, hour = 11, sky = "sun"},
    {name = "dorf", x = 700, z = -1400, yaw = -0.45, pitch = 0.06, hour = 14, sky = "sun"},
    {name = "forst", x = -2894, z = -2680, yaw = 0.44, pitch = 0.05, hour = 13, sky = "sun"},
    {name = "pass", x = -914, z = -4001, yaw = 0.13, pitch = 0.08, hour = 9, sky = "sun"},
}

return function(client, game)
    local output = arg[3] or "build/grass"
    assert(os.ensureDirectory(output))
    Scenes.resize(1600, 1000)
    Scenes.start(client, game)
    client.scene:configure(film())
    for _, scene in ipairs(scenes) do
        if not arg[4] or arg[4] == scene.name then
            Scenes.enter(client, game, scene)
            Scenes.settle(client)
            for i = 1, 60 do client:render(i / 60) end
            client:render(1, output .. "/" .. scene.name .. ".png")
            print(scene.name)
        end
    end
end
