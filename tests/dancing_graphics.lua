if arg[3] == "ruby" then return require("tests.dancing_club_graphics") end

local Game = require("games.linden")
local Bar = require("games.linden.dancing.bar")
local Dancing = require("games.linden.dancing")
local Inbox = require("games.linden.social.inbox")
local Store = require("games.linden.dancing.store")
local Style = require("games.linden.client")
local Templates = require("games.linden.editor.templates")

-- check3d dancing renders a small floor in front of the café with the bar of the dance mode, at several moments.
local dt = 1 / 30
window.open(1240, 780, "Tanzmodus", true)
window.limit(0)
assert(os.ensureDirectory("build/dancing"))
local fonts = require("engine.client.fonts").new()
local world = require("engine.world").new(Game.layout)
local scene = require("engine.client.scene").new(world, Style, fonts)
local camera = require("engine.client.camera").new()
Store.current = setmetatable({key = "", persist = false}, Store)
world.time, world.players = 60, {}
for i, place in ipairs({{-3, 13, 2.6}, {1.2, 10.8, 1}, {-4.2, 10.2, 4}, {3.4, 13.4, 1.4}}) do
    local player = Game.spawn(i, "Tanz" .. i)
    player.x, player.z, player.yaw = place[1], place[2], place[3]
    player.state.look, player.level, player.distance = Templates.codes[(i - 1) % #Templates.codes + 1] or Templates.codes[5], 0, 0
    world.players[i] = player
end
local me, inbox = world.players[1], Inbox.new()
local view = {me = me, players = world.players, world = world, inbox = inbox}

local function act(i, action) return Game.action(world, world.players[i], world.players, action) end

local function wait(seconds, move)
    for _ = 1, seconds / dt do
        world.time = world.time + dt
        for i, player in ipairs(world.players) do
            local x, z = player.x, player.z
            Game.step(world, player, i == 1 and move or nil, dt)
            player.distance = player.distance + math.sqrt((player.x - x)^2 + (player.z - z)^2)
            Dancing.report(player, function(id, text) if id == 1 then inbox:receive(text) end end)
        end
        scene:update(me, world.players, world.time, true)
    end
end

local function capture(name)
    camera.yaw, camera.pitch = 0.5, 0.2
    camera:place(world, Style.viewpoint(camera, me, scene.avatars[1]))
    camera.yaw, camera.pitch = 0.5, 0.2
    camera:place(world, Style.viewpoint(camera, me, scene.avatars[1]))
    scene:render(me, world.players, camera, world.time)
    assert(Bar.draw(view, fonts))
    assert(window.screenshot("build/dancing/" .. name .. ".png"))
    window.finish()
    print("PASS " .. name)
end

wait(0.5)
for i, id in ipairs({20, 20, 30, 27}) do assert(act(i, "emote:" .. id)) end
wait(2)
assert(act(1, "emote:22"))
wait(dt)
capture("wechsel")
wait(4)
assert(act(1, "dance:with:2"))
wait(1.4)
capture("unterwegs")
wait(4)
assert(act(2, "dance:join:1"))
wait(1)
capture("zu_zweit")
assert(act(1, "dance:perform:20x2.22x1.25x1"))
wait(1)
local stage = inbox.dance
stage:turn(me, 20)
capture("choreografie")
stage.draft = {{id = 20, loops = 2}, {id = 22, loops = 1}, {id = 24, loops = 1}, {id = 25, loops = 2}}
stage:turn(me, 54)
capture("bauen")
