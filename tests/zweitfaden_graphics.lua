local Game = require("games.linden")
local target = assert(require("games.linden.island.atlas").targets.zweitfaden)
local Scene = require("engine.client.scene")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1, "Mira")
local output = arg[3] or "build/zweitfaden"
assert(os.ensureDirectory(output))
window.open(1440, 900, "Lindenholm · Zweitfaden", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local origin, actors, time = target.origin, {}, 0

local function point(x, depth, h)
    return {x = origin.x+x, y = world:height(origin.x, origin.z)+h, z = origin.z-depth}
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
    for id, actor in pairs(actors) do
        for i = 1, 15 do scene.avatars[id]:animate(actor, time+i/10, actors, world) end
    end
    scene:render(player, actors, camera, time+1.5)
    assert(scene.objects.cache[world.objects.library.zweitfaden_haus].model)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    print("PASS " .. name)
end

capture("kanalweg", -8.7, -13.1, -.28, .53, 3.38, 51, 10)
capture("gasse", -12.5, 1.79, -12.5, 16.4, 2.45, 54)
capture("eingang", 0, -target.distance, 0, .24, 2.26, 57, 10)
capture("abend", 4.1, -10.5, 0, .23, 2.06, 55, 21)
capture("schaufenster", -4.4, -2.94, -5.3, .92, 1.47, 49)
player.x, player.z = origin.x, origin.z+1.2
assert(Game.action(world, player, {player}, "use"))
capture("offen", 0, -1.2, 0, 5.23, 1.39, 67)
assert(Game.action(world, player, {player}, "use"))
capture("laden", .16, 1.31, .12, 8.45, 1.46, 67)
capture("rundgang", .7, 9.41, -.16, 1.76, 1.27, 67)
capture("auswahl", -1.02, 2.14, -5.09, 5.19, 1.27, 62)
capture("flicken", -4.97, 5.82, -4.01, 7.61, 1.19, 48)
capture("kasse", 2.1, 5.06, 4.97, 7.66, 1.38, 59)
capture("anprobe", -2.29, 11.46, -3.27, 15.23, 1.19, 63)
capture("wc", -7.86, 11.63, -6.99, 14.33, 1.12, 69)
capture("lager", 1.73, 11.53, 1.63, 15.23, 1.28, 68)
capture("regal", 2.31, 12.62, 4.83, 13.3, 1.21, 64)
player.x, player.z = origin.x+4.02, origin.z-13.45
assert(Game.action(world, player, {player}, "use"))
capture("durchgang", 2.31, 12.62, 4.83, 13.3, 1.21, 64)
capture("sammlung", 5.74, 12.18, 7.17, 15.34, 1.08, 64)

local guest = Game.spawn(2, "Gast")
guest.x, guest.z = origin.x+1.285, origin.z-13.51
guest.state.look = require("games.linden.editor.templates").codes[3]
actors[2] = guest
assert(Game.action(world, guest, actors, "use") and guest.seatObject.shape.id == "polizei_drehstuhl")
capture("naehplatz", 3.39, 13.26, 1.22, 14.93, 1.14, 56)
