local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Templates = require("games.linden.editor.templates")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local target = assert(Atlas.targets.moewenhof)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
local output = arg[3] or "build/moewenhof"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Möwenhof", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player, actors, time = Game.spawn(1, "Mira"), {}, 0

local function point(x, y, z)
    return {x = origin.x+c*x+s*z, y = base+y, z = origin.z-s*x+c*z}
end

-- Inspect the real venue from walkable eye positions without a network or audio session.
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
        local avatar = scene.avatars[2]
        for i = 1, 17 do avatar:animate(actors[2], time+i/10, actors, world) end
        if actors[2].state.bed then assert(avatar.motion.lying == 1) end
    end
    scene:render(player, actors, camera, time + 1.7)
    assert(scene.objects.cache[world.objects.library.moewenhof_haus].model and not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end

local function use(x, z, verb, model, template)
    local guest, spot = Game.spawn(2, "Emil"), point(x, 0, z)
    guest.x, guest.z, guest.state.look = spot.x, spot.z, Templates.codes[template or 3]
    assert(not world:blocked(guest.x, guest.z, Game.radius))
    local action, selected = Game.interaction(world, guest, {[2] = guest})
    assert(action == verb and (selected.object or selected.item).shape.id == model)
    assert(Game.action(world, guest, {[2] = guest}, "use"))
    if template then actors[2] = guest end
end

capture("strasse", 4.65, 17.65, .56, 2.9, 0, 48, 9)
capture("portal", 0, target.distance, 0, 2.27, 0, 53, 9)
capture("abend", -3.72, 10.1, 0, 2.2, 0, 53, 21)
capture("flur", 0, -.68, -.52, 1.49, -4.75, 67)
capture("aushang", -.45, -1.32, -1.9, 1.58, -1.36, 61)
capture("post", .442, -1.47, 1.9, 1.42, -1.36, 53)
capture("garten", -.43, -11.42, -6.19, 1.33, -10.47, 62)
capture("inselrad", 8.834, -11.713, 10.334, .792, -13.47, 51, 10)
capture("rosen", 3.029, 3.119, 7.386, 1.329, .15, 59, 9)
capture("querweg", -13.617, -11.258, .12, 1.321, -11.258, 56, 10)
capture("abendhof", 5.52, -10.75, -.25, 1.966, -11.17, 66, 22)
capture("spalier", -10.414, -4.189, -9.73, 1.381, -6.397, 61, 11)
capture("laubengang", -.51, -7.78, .29, 1.58, -15.42, 63)
capture("gartenhaus", .14, -14.67, .57, 1.46, -19.54, 59)

capture("backbord", -2.812, -3.09, -7.46, 1.07, -2.37, 59)
capture("koje", -6.512, -5.296, -8.449, 1.184, -6.627, 67)
capture("bernstein", 5.283, -3.188, 8.762, 1.14, -2.667, 62)
capture("bernstein_schlafen", 6.396, -5.244, 8.636, 1.169, -6.818, 63)
capture("kueche", 5.544, -3.628, 4.091, 1.146, -.648, 56)
capture("bad", 3.13, -5.308, 3.856, 1.083, -7.154, 76)
capture("schilf", -7.343, -17.887, -9.989, 1.081, -17.282, 64)
capture("schilf_schlafen", -6.827, -20.236, -9.552, 1.238, -22.479, 59)
capture("weitblick", 7.745, -18.151, 10.688, 1.027, -17.155, 64)
capture("essen", 8.347, -18.291, 5.441, 1.197, -15.686, 61)
capture("weitblick_schlafen", 6.674, -20.424, 10.404, 1.224, -21.919, 55)
capture("seekarte", 8.864, -22.127, 7.902, .834, -22.958, 42, 16)
use(-1.37, -3.03, "open", "moewenhof_tuer")
capture("offen", .4, -3.14, -4.04, 1.308, -3.06, 61)
use(7.811, -3.131, "sit", "moewenhof_sofa", 3)
capture("sitzprobe", 6.224, -2.046, 8.734, 1.072, -3.794, 57, 19.5)
use(-9.72, -20.87, "rest", "motel_doppelbett", 6)
capture("nachtruhe", -6.827, -20.236, -9.625, 1.118, -22.413, 56, 22)
print("PASS Möwenhof, four flats, porch, gardens, seating and rest")
