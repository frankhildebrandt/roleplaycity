local Actors = require("engine.client.actors")
local Scenes = require("tests.render_scenes")
local Templates = require("games.linden.editor.templates")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local film = require("tests.film")
local folder = "build/konsum/"

-- check3d konsum-welt ARTICLE [seconds] [film] [speed]. One person by the quay with the bar on the screen. "film" stores every
-- third frame for a film with 20 pictures a second, otherwise one picture a second.
return function(client, game)
    local id, seconds, moving, speed = arg[3], tonumber(arg[4] or 6), arg[5] == "film", tonumber(arg[6] or 0)
    os.ensureDirectory(folder:sub(1, -2))
    Scenes.resize(960, 720)
    Scenes.start(client, game)
    local values = Options.read()
    Presets.apply(values, 4)
    client.scene:configure(film(values))
    for _, item in ipairs(Scenes.list) do
        if item.name == "kai-mittag" then Scenes.enter(client, game, item) end
    end
    local session, me = client.session, client.session.players[1]
    me.state.look = Templates.codes[id:byte() % 8 + 2]
    client.actors = Actors.new(client.style.snap)
    client.scene.avatars = {}
    client.camera.yaw, client.camera.pitch, client.camera.zoom = 2.55 - me.yaw, 0.10, 2.8
    local yaw = client.camera.yaw
    local x, z, time = me.x, me.z, 100
    clock.now = function() return time end
    local climate = client.world.environment
    local begun = climate.seconds
    for i = -60, seconds * 60 do
        local age = i / 60
        time = 101 + age
        climate.seconds = begun + age + 1
        me.state.consume, me.state.consumeAge = age >= 0 and id or nil, age >= 0 and math.floor(age) or nil
        me.speed = speed
        me.x, me.z = x - math.sin(me.yaw) * speed * (age + 1), z - math.cos(me.yaw) * speed * (age + 1)
        client.camera.yaw = yaw
        client.actors:update(session.players, 1 / 60)
        local wanted = age >= 0 and i % (moving and 3 or 60) == 0
        client:render(time, wanted and ("%s%s-%04d.png"):format(folder, id, moving and i / 3 or age) or nil)
    end
    print("PASS konsum-welt")
end
