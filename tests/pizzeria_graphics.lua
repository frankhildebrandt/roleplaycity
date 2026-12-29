-- Real Lindenholm views at standing eye height. The cellar uses the same scene and terrain.
local Game = require("games.linden")
local target = assert(require("games.linden.island.atlas").targets.pizzeria)
local Levels = require("games.linden.levels")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local origin = target.origin
local output = arg[3] or "build/pizzeria/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, target.name, true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player = Game.spawn(1, "Mira")
local actors, time = {}, 0

local function capture(name, x, depth, tx, td, ty, fov, hour, level)
    local view = Levels.view(world, level)
    player.x, player.z, player.state.floor = origin.x + depth, origin.z + x, level or 0
    assert(not view:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
    local eye = {x = player.x, z = player.z, y = view:height(player.x, player.z) + 1.64}
    local aim = {x = origin.x + td, z = origin.z + tx, y = ty}
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 16)
    time = time + 2
    scene:update(player, actors, time, true)
    if actors[2] then
        for frame = 1, 15 do
            scene.avatars[2]:animate(actors[2], time + frame/10, actors, world)
        end
    end
    scene:render(player, actors, camera, time + 1.5)
    assert(scene.objects.cache[world.objects.library.pizzeria_haus].model and not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    print(name)
end

capture("fassade", 5.85, -16.18, 0, .4, 3.04, 42, 16)
capture("schild", 0, -target.distance, 0, 0, 2.98, 54, 17)
capture("abend", -5.24, -12.98, 0, .31, 2.92, 48, 21)
capture("karte", .838, -3.27, 2.33, -1.823, .901, 46)
capture("gastraum", -.602, 1.49, 1.32, 6.96, 1.48, 65)
capture("nischen", -.78, 5.47, -6.615, 3.46, 1.23, 55, 20)
capture("theke", 1.143, 4.397, 1.26, 7.731, 1.54, 56, 20)
capture("ofen", .081, 8.19, 1.23, 10.468, 1.355, 59, 20)
capture("kueche", 3.299, 10.715, 6.761, 8.549, 1.237, 61)
capture("kuehlraum", -1.034, 12.77, -5.33, 14.19, 1.484, 67)
capture("umkleide", 3.881, 12.371, 1.747, 14.62, 1.097, 68)
capture("buero", 5.295, 12.463, 8.129, 13.445, 1.115, 64)
capture("wc", -7.982, 8.187, -7.187, 11.087, 1.165, 67)
capture("wegweiser", -3.995, 4.664, -5.361, 7.263, 1.842, 68)
capture("treppe", -5, 7.943, -5, 12.92, -1.67, 58, 18)
capture("abstieg", -5, 10.452, -5, 13.11, -1.53, 61, 18, 3)
capture("aufstieg", -5, 13.227, -5, 7.854, 1.76, 62, 18, 1)
capture("keller", -3.01, 13.015, .068, 8.17, -1.446, 61, 18, 1)
capture("fasslager", 2.958, 10.737, .419, 13.241, -1.894, 54, 18, 1)
capture("weinregale", .435, 7.17, -.508, 5.426, -1.678, 63, 18, 1)
local guest = Game.spawn(2, "Gast")
guest.x, guest.z, guest.state.look = origin.x + 3.31, origin.z - 7.961, Templates.codes[3]
assert(not world:blocked(guest.x, guest.z, Game.radius))
assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject.shape.id == "restaurant_bank")
assert(guest.x - origin.x < 3, "Guest chose the other booth")
actors[2] = guest
capture("sitzprobe", -5.21, 3.589, -7.65, 2.194, 1.027, 49, 19)
assert(Game.action(world, guest, {[2] = guest}, "use") and not guest.state.sitting)
guest.x, guest.z, guest.state.floor = origin.x + 10.434, origin.z + 1.385, 1
assert(not Levels.view(world, 1):blocked(guest.x, guest.z, Game.radius))
assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject.shape.id == "restaurant_stuhl")
assert(guest.x - origin.x > 10, "Guest chose the near side of the table")
capture("verkostung", 1.986, 7.408, -.092, 9.931, -1.623, 56, 20, 1)
print("PASS Glutmöwe exterior, dining, staff rooms, cellar and guest seating")
