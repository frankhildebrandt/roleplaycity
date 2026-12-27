local Game = require("games.linden")
local target = assert(require("games.linden.island.atlas").targets.speicher)
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local origin = target.origin
local angle = math.rad(origin.yaw)
local c, s = math.cos(angle), math.sin(angle)
local floor = world:height(origin.x, origin.z)
local output = arg[3] or "build/speicher"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Speicher 7", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player = Game.spawn(1, "Mira")
local actors, time = {}, 0

local function point(x, depth, y)
    return {x = origin.x + c*x - s*depth, z = origin.z - s*x - c*depth, y = floor + y}
end

-- Render the island without a session, network or audio devices.
local function capture(name, x, depth, tx, td, ty, fov, hour)
    local eye, aim = point(x, depth, 1.64), point(tx, td, ty)
    player.x, player.z = eye.x, eye.z
    assert(not world:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 14)
    time = time + 2
    scene:update(player, actors, time, true)
    if actors[2] then
        for frame = 1, 15 do
            scene.avatars[2]:animate(actors[2], time + frame/10, actors, world)
        end
    end
    scene:render(player, actors, camera, time + 1.5)
    assert(scene.objects.cache[world.objects.library.speicher_haus].model and not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end

capture("fassade", 5, -22.3, 0, .4, 3.13, 39, 8)
capture("schild", 0, -target.distance, 0, 0, 2.98, 49, 8)
capture("abend", -4.74, -12, 0, .35, 2.87, 49, 21)
local outside = point(0, -1.14, 1.64)
player.x, player.z = outside.x, outside.z
assert(Game.action(world, player, {player}, "use"))
capture("offen", 0, -1.14, .26, 5, 1.63, 66)
assert(world:trace(outside, point(0, 1.4, 1.64)) == 1)
assert(Game.action(world, player, {player}, "use"))
capture("empfang", -.26, 1.04, 3.5, 3.13, 1.47, 59)
capture("warten", .68, 4.93, -2.63, 2.43, 1.26, 53)
capture("flur", 0, 3.47, 0, 10.96, 1.8, 63)
capture("wegweiser", -2.02, 6.72, -8.13, 6.75, 1.92, 63)
capture("leitung", -8.37, 4.81, -10.58, 2.02, 1.12, 61)
capture("booking", -6.51, 1.13, -4.74, 2.69, 1.21, 64)
capture("wc", 7.46, 4.81, 7.65, 1.52, 1.05, 54)
capture("regie", -3.61, 8.91, -5.2, 12.21, 1.36, 61)
capture("booth", -9.27, 9.01, -10.49, 11.46, 1.31, 62)
capture("aufnahme", -3.58, 14.74, -7.91, 18.24, 1.51, 60)
capture("buehne", -8.04, 14.66, -7.84, 19.8, 1.62, 61, 21)
capture("mix", 3.15, 8.98, 4.9, 12.56, 1.34, 57)
capture("lager", 9.2, 8.99, 10.16, 11.88, 1.02, 64)
capture("video", 5.57, 14.65, 8.46, 18.19, 1.59, 64)
capture("schnitt", 6.29, 17.98, 4.61, 19.63, 1.04, 57)
capture("lounge", .15, 16.97, -.09, 20.25, 1.27, 65)
local guest = Game.spawn(2, "Gast")
local position = point(-4.07, 11.36, 0)
guest.x, guest.z, guest.state.look = position.x, position.z, Templates.codes[3]
assert(not world:blocked(guest.x, guest.z, Game.radius))
assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject.shape.id == "polizei_drehstuhl")
actors[2] = guest
capture("sitzprobe", -7.31, 10.05, -5, 11.88, 1.2, 57)
print("PASS Speicher 7 exterior, interior, stage lighting and occupied control room")
