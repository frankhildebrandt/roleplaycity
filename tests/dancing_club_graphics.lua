local Game = require("games.linden")
local Poles = require("games.linden.poles")
local Ruby = require("games.linden.klint.clubs.ruby.plan")
local Sites = require("games.linden.klint.clubs.sites")
local Style = require("games.linden.client")
local Templates = require("games.linden.editor.templates")

-- check3d dancing ruby shows the places for dancers in Ruby Rooms: both poles, the stage, the runway and a cabin.
local dt, origin = 1 / 30, Sites["7 East Cut Avenue"].origin
window.open(1240, 780, "Ruby Rooms", true)
window.limit(0)
assert(os.ensureDirectory("build/dancing"))
local fonts = require("engine.client.fonts").new()
local world = require("engine.world").new(Game.layout)
local scene = require("engine.client.scene").new(world, Style, fonts)
local camera = require("engine.client.camera").new()
world.environment = Game.environment.preview(22.25)
world.time, world.players = 60, {}
local places = {
    {Ruby.poles[1][1] + 0.45, Ruby.poles[1][2] + 0.2, 38}, {Ruby.poles[2][1] + 0.45, Ruby.poles[2][2] + 0.2, 40},
    {-3.1, -15.6, 70}, {1.7, -15.6, 63}, {-0.7, -12.2, 97}, {5.2, Ruby.cabins[1] - 1.5, 124},
}
for i, place in ipairs(places) do
    local player = Game.spawn(i, "Tanz" .. i)
    player.x, player.z, player.yaw = origin.x + place[1], origin.z + place[2], math.pi
    player.state.look, player.level, player.distance = Templates.codes[i + 1], 0, 0
    world.players[i] = player
end
assert(Poles.near(world.players[1]) and Poles.near(world.players[2]))

local function wait(seconds)
    for _ = 1, seconds / dt do
        world.time = world.time + dt
        for _, player in ipairs(world.players) do Game.step(world, player, nil, dt) end
        scene:update(world.players[1], world.players, world.time, true)
    end
end

local function capture(name, i, yaw, pitch)
    for _ = 1, 2 do
        camera.yaw, camera.pitch = yaw, pitch
        camera:place(world, Style.viewpoint(camera, world.players[i], scene.avatars[i]))
    end
    scene:render(world.players[i], world.players, camera, world.time)
    assert(window.screenshot("build/dancing/ruby_" .. name .. ".png"))
    window.finish()
    print("PASS " .. name)
end

wait(0.5)
for i, place in ipairs(places) do assert(Game.action(world, world.players[i], world.players, "emote:" .. place[3]), i) end
for round = 1, 3 do
    wait(2.6)
    capture("laufsteg_" .. round, 1, 0.15, 0.1)
    capture("buehne_" .. round, 2, 0.1, 0.12)
end
capture("steg", 5, -0.3, 0.1)
capture("kabine", 6, 0, 0.25)
