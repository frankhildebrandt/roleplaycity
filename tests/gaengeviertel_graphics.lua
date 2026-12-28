local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local target = assert(Atlas.targets.gaengeviertel)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
local output = arg[3] or "build-next-gaengeviertel/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Gängeviertel", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player, actors, time = Game.spawn(1, "Mira"), {}, 0

local function point(x, y, z)
    return {x = origin.x+c*x+s*z, y = base+y, z = origin.z-s*x+c*z}
end

-- Keep the camera inside a walkable spot and use the actual light hooks, with no audio session.
local function capture(name, x, z, tx, ty, tz, fov, hour, height)
    local eye, aim = point(x, height or 1.64, z), point(tx, ty, tz)
    player.x, player.z = eye.x, eye.z
    assert(not world:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 14)
    time = time+2
    scene:update(player, actors, time, true)
    for id, actor in pairs(actors) do
        for frame = 1, 18 do scene.avatars[id]:animate(actor, time+frame/10, actors, world) end
    end
    scene:render(player, actors, camera, time+1.8)
    assert(not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end

local function guest(x, z, model, template)
    local visitor, p = Game.spawn(2, "Emil"), point(x, 0, z)
    visitor.x, visitor.z, visitor.state.look = p.x, p.z, Templates.codes[template]
    assert(not world:blocked(p.x, p.z, Game.radius), model .. " approach blocked")
    actors[2] = visitor
    local action, item = Game.interaction(world, visitor, actors)
    assert(item and (item.object or item.item).shape.id == model, model)
    assert(Game.action(world, visitor, actors, "use"))
    assert(action == "sit" and visitor.state.sitting or action == "rest" and visitor.state.bed)
end

capture("ueberblick", 0, .35, 0, 0, -18.73, 52, 13, 47)
capture("strasse", -3.1, 13.42, 0, 3.78, -.33, 54, 9)
capture("tor", 0, target.distance, 0, 2.71, 0, 52, 16)
capture("einfahrt", -.32, 1.7, .07, 1.69, -8.1, 58, 12)
capture("weiche", .24, -4.85, 0, 1.83, -10.37, 57, 14)
capture("seilerhof", -5.28, -15.44, -13.8, 2.168, -20.57, 59, 15)
capture("clubhaus", -11.582, -16.227, -14.934, 2.323, -20.569, 62, 17)
capture("schlot", 17.16, -18.18, 19.88, 5.57, -13.7, 72, 16)
capture("zinkhof", 4.94, -19.03, 12.31, 2.27, -24.86, 61, 10)
capture("zuhause", 6.84, -24.91, 5.609, 2.031, -30.4, 61, 9)
capture("hofbaum", 11.14, -19.28, 8.066, 2.364, -27.62, 57, 14)
capture("ruder", -12.675, -5.92, -11.41, 1.439, -9.636, 62, 15)
capture("hintergasse", -4.267, -29.91, -5.875, 1.58, -22.16, 57, 11)
capture("querung", -6.21, -18.76, 5.55, 1.87, -18.49, 56, 16)
capture("durchgang", -12.63, -.878, -12.63, 1.67, -10.08, 57, 15)
capture("nacht", .72, 7.3, 0, 2.58, -.52, 55, 23)
capture("abend", -5.26, -14.31, -13.92, 1.88, -20.28, 58, 21)
capture("werkstatt", 5.22, -19.33, 13.19, 2.04, -24.34, 57, 22)
capture("seilerei", -14.398, -22.464, -18.22, 1.35, -24.24, 68)
capture("tresen", -18.15, -25.737, -15.86, 1.321, -23.894, 65, 20)
capture("skat", -16.843, -27.703, -19.87, 1.13, -28.687, 59, 21)
capture("wohnung", -6.74, -24.38, -11.23, 1.26, -22.54, 64, 15)
capture("kammer", -10.36, -27.49, -11.71, 1.17, -29.42, 67, 14)
capture("duschbad", -8.42, -27.46, -7.52, 1.18, -29.61, 64)
capture("presse", 14.27, -23.84, 17.68, 1.33, -22.29, 65)
capture("werkbank", 18.89, -25.67, 20.813, 1.32, -21.955, 63)
capture("nieten", 17.92, -28.06, 15.346, 1.172, -28.751, 63)
capture("wohnzimmer", 6.74, -31.53, 2.396, 1.265, -32.881, 66)
capture("kueche", 4.74, -33.28, 9.01, 1.26, -32.38, 63)
capture("schlafzimmer", 4.45, -35.92, 3.31, 1.16, -37.8, 67)
capture("bad", 7.69, -35.83, 8.21, 1.17, -38.31, 64)
guest(-19.4, -25.3, "kneipe_polsterbank", 3)
capture("stammtisch", -17.769, -22.399, -19.597, 1.185, -24.36, 57, 21)
guest(16.78, -28.47, "restaurant_stuhl", 5)
capture("gespraech", 14.726, -30.168, 15.742, 1.215, -28.551, 66)
guest(-12.12, -29.02, "motel_einzelbett", 2)
capture("koje", -10.36, -27.49, -11.447, .89, -29.23, 62, 22)
guest(2, -37.9, "motel_doppelbett", 6)
capture("nachtruhe", 4.697, -35.83, 3.025, .945, -37.81, 57, 23)
for _, model in ipairs({"ganghof_seilerei", "ganghof_blechwerk", "ganghof_wohnhaus", "ganghof_tuer"}) do
    assert(scene.objects.cache[world.objects.library[model]].model, model)
end
print("PASS Gängeviertel alleys, yards, furnished homes, club, workshop and night lights")
