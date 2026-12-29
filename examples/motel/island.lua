-- Verify the registered coastal site with the real island surface and client scenery.
local Scene = require("engine.client.scene")
local World = require("engine.world")
local Game = require("games.linden")
local client = require("games.linden.client")
local Atlas = require("games.linden.island.atlas")

return function(fonts, directory)
    local world = World.new(Game.layout)
    local style = setmetatable({fov = 61, preview = Game.environment.preview(14)}, {__index = client})
    local scene = Scene.new(world, style, fonts)
    local player = Game.spawn(1, "Nora")
    assert(Game.action(world, player, {player}, "travel:motel"))
    local origin = Atlas.targets.motel.origin
    local ground = world:height(origin.x, origin.z)
    local function view(name, eye, target)
        local camera = {
            eye = {x = origin.x+eye[1], y = ground+eye[2], z = origin.z+eye[3]},
            target = {x = origin.x+target[1], y = ground+target[2], z = origin.z+target[3]},
            yaw = math.atan2(target[1]-eye[1], eye[3]-target[3]),
            floor = ground + player.state.floor*3.84,
        }
        scene:update(player, {}, 3, true)
        scene:render(player, {}, camera, 3)
        assert(window.screenshot(directory .. "/" .. name .. ".png"))
        window.finish()
    end
    view("insel", {11.6, 22.8, 31.7}, {10.5, 2.8, 3.2})

    style.fov = 62
    player.x, player.z, player.state.floor = origin.x+25.81, origin.z+8.562, 1
    assert(Game.location(world, player) == "Motel Strandläufer · 1. OG")
    view("insel20", {25.81, 5.383, 8.562}, {28.243, 5.043, 10.101})
    print("PASS Lindenholm, registered site, player arrival and room 20")
end
