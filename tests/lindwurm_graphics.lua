local Game = require("games.linden")
local target = assert(require("games.linden.island.atlas").targets.lindwurm)
local Scene = require("engine.client.scene")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1, "Mira")
local output = arg[3] or "build/lindwurm"
assert(os.ensureDirectory(output))
window.open(1440, 900, "Lindenholm · Lindwurm-Apotheke", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local house, actors, time = target.house, {}, 0

-- Distances along Nordwall and depth into the house, as in the building plan.
local function point(x, depth, h)
    return {x = house.x-x, y = world:height(house.x, house.z)+h, z = house.z+depth}
end

local function use()
    assert(Game.action(world, player, {player}, "use"))
    Game.updateDoors(world, {player}, 1, Game.radius)
end

-- Keep the camera at walking height and render the island, including the neighbouring plots.
local function capture(name, x, depth, tx, td, ty, fov, hour)
    if arg[4] and arg[4] ~= name then return end
    local eye, aim = point(x, depth, 1.64), point(tx, td, ty)
    player.x, player.z = eye.x, eye.z
    assert(not world:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    style.fov = fov
    world.environment = Game.environment.preview(hour or 14)
    time = time + 2
    scene:update(player, actors, time, true)
    scene:render(player, actors, camera, time+1.5)
    assert(scene.objects.cache[world.objects.library.lindwurm_haus].model)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    print("PASS " .. name)
end

capture("kreuzung", -18.5, -9.5, -4.5, 2, 4.9, 62, 10)
capture("eingang", -12.4, -2.4, -8.1, 1.9, 2.5, 62, 10)
capture("nordwall", 6, -9.6, -2, 0, 4.2, 66, 10)
capture("marktgasse", -15.6, 13.5, -9.6, 3.5, 3.7, 62, 15)
capture("abend", -15.2, -8.2, -6.2, 2, 2.9, 62, 21)
capture("schaufenster", -4.4, -3, -4.8, .9, 1.35, 52)
player.x, player.z = target.origin.x+.9, target.origin.z-.9
use()
capture("offen", -9.6, .4, -3.4, 5.4, 1.4, 68)
player.x, player.z = target.origin.x+.9, target.origin.z-.9
use()
capture("laden", -7.2, 2.6, -2.4, 6, 1.35, 72)
capture("rundgang", .9, 1.9, -7.2, 5.6, 1.35, 70)
capture("kasse", -4.3, 2.8, -4.1, 6.2, 1.2, 62)
capture("waren", -2.6, 3.2, -2.5, 4.35, 1.1, 44)
capture("bedienung", -6.4, 5.5, .8, 4.3, 1.1, 66)
capture("scheibe", .6, 2.3, 5.2, 3, 1.25, 62)
capture("rezeptur", 3.3, 4.9, 7.6, 2.7, 1.1, 70)
capture("salben", 7.2, 4.35, 6.1, 3.2, 1.02, 58)
capture("lager", -1.2, 7.8, 7.5, 9.1, 1.1, 72)
capture("nachtdienst", -3.9, 7.7, -8.6, 9, .95, 74)
-- By day the shutter covers the hatch, at night it is open and the shop door locked.
local Night = require("games.linden.doors.night")
require("games.linden.jobs.locks").prepare(world)
capture("klappe", -12.6, 10.6, -10, 8.8, 1.35, 52, 15)
Night.step(world, function() return true end)
world.environment = Game.environment.preview(23)
Night.step(world, function() return true end)
capture("nachtklappe", -12.6, 10.6, -10, 8.8, 1.35, 52, 23)
capture("marktnacht", -15.6, 13.5, -9.6, 5.5, 2.4, 62, 23)
world.environment = Game.environment.preview(14)
Night.step(world, function() return true end)
capture("hof", 12.6, 14, 6.5, 10.4, 2, 66)
