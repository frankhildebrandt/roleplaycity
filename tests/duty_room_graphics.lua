local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Rooms = require("games.linden.duty.rooms")
local targets = require("games.linden.island.atlas").targets
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build-next-spinde"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Umkleiden", true)
window.limit(0)
local fonts = require("engine.client.fonts").new()
local scene = require("engine.client.scene").new(world, require("games.linden.client"), fonts)

-- Render from standing height on the actual island without starting a session or audio.
local function room(id, venue, sign)
    local origin, pose = targets[venue].origin, Rooms.center(id)
    local player = Game.spawn(1, "Mira")
    player.state.floor = pose.floor
    local layer = Levels.view(world, pose.floor)
    local ground = layer:height(pose.x, pose.z)
    local function capture(name, x, z, tx, ty, tz, model)
        player.x, player.z = x, z
        assert(not layer:blocked(x, z, Game.radius))
        local camera = {
            eye = {x = x, y = ground + 1.64, z = z},
            target = {x = tx, y = ground + ty, z = tz},
            yaw = math.atan2(tx - x, z - tz), ground = ground,
        }
        assert(world:trace(camera.eye, camera.target) == 1, name)
        scene:update(player, {}, 2, true)
        scene:render(player, {}, camera, 2)
        assert(scene.objects.cache[world.objects.library[model]].model and not window.visible())
        assert(window.screenshot(output .. "/" .. name .. ".png"))
        window.finish()
    end
    if id == 1 then
        capture("stadt-flur", origin.x - 3.1, origin.z - 1.6, origin.x - 3.1, 2.2, origin.z - 5.84, sign)
    else
        capture("klinik-foyer", origin.x + .7, origin.z - 1.9, origin.x + 5.58, 1.98, origin.z - 1.16, sign)
        capture("klinik-eingang", origin.x + 5.42, origin.z - 1.24, origin.x + 7.72, 1.2, origin.z - 1.34,
                "klinik_umkleidewand")
    end
    capture(venue .. "-spinde", pose.x, pose.z, pose.x - math.sin(pose.yaw), 1.4,
            pose.z - math.cos(pose.yaw), "polizei_schliessfach")
end

room(1, "stadt", "polizei_umkleide")
room(2, "krankenhaus", "klinik_umkleideschild")
print("PASS duty room signs and lockers")
