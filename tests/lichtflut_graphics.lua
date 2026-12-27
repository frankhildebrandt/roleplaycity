local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local target = assert(Atlas.targets.lichtflut)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
local output = arg[3] or "build/lichtflut"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lichtflut", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player, actors, time = Game.spawn(1, "Mira"), {}, 0

local function point(x, y, z)
    return {x = origin.x+c*x+s*z, y = base+y, z = origin.z-s*x+c*z}
end

-- Keep the camera at player height and exercise the real venue lights without an audio session.
local function capture(name, x, z, tx, ty, tz, fov, hour)
    local eye, aim = point(x, 1.64, z), point(tx, ty, tz)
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
    assert(scene.objects.cache[world.objects.library.lichtflut_haus].model and not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end

local function sit(id, x, z)
    local guest, spot = Game.spawn(2, "Emil"), point(x, 0, z)
    guest.x, guest.z, guest.state.look = spot.x, spot.z, Templates.codes[3]
    assert(not world:blocked(guest.x, guest.z, Game.radius))
    assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject.shape.id == id)
    actors[2] = guest
end

capture("fassade", 7.3, 19.8, 1.15, 2.6, 0, 47, 9)
capture("eingang", 0, target.distance, 0, 2.05, 0, 49, 9)
capture("abend", -1.6, 9.2, 0, 2.24, 0, 46, 21)
capture("empfang", .14, -.86, -2.35, 1.21, -2.76, 62)
capture("foyer", -.22, -1.08, .74, 1.37, -5.72, 65)
capture("buero", -9.19, -4.25, -10.84, 1.05, -2.09, 63)
capture("lounge", 5.85, -4.1, 10.02, 1.21, -2.45, 59)
capture("maske", 7.64, -3.13, 4.66, 1.13, -2.23, 54)
capture("flur", -.55, -6.35, .29, 1.67, -10.35, 66)
capture("regie", -6.35, -8.97, -8.64, 1.33, -12.56, 61)
capture("kabine", -2.08, -10.97, -3.4, 1.42, -12.81, 64)
capture("aufnahme", -2.5, -15.36, -8.82, 1.19, -18.64, 56)
capture("blickfenster", -10.3, -17.25, -8.12, 1.59, -13.1, 54)
capture("mix", 9.46, -8.86, 10.67, 1.25, -12.25, 56)
capture("lager", 5.68, -8.58, 6.66, .97, -11.94, 60)
capture("wc", 2.15, -8.56, 4.19, 1.12, -9.39, 67)
capture("video", 2.18, -14.83, 7.37, 1.78, -19.61, 64)
capture("set", 6.09, -14.72, 7.26, 1.8, -20.71, 66)
capture("tageslicht", 3.33, -20.47, 11.6, 2.26, -18.3, 53)
sit("polizei_drehstuhl", -7.84, -10.87)
capture("sitzprobe", -11.18, -9.48, -8.67, 1.2, -11.62, 56)
sit("lichtflut_sofa", 10.55, -3.49)
capture("warten", 8.67, -1.95, 10.37, 1.13, -4.25, 55)
print("PASS Lichtflut front, lobby, production rooms, daylight stage and evening lights")
