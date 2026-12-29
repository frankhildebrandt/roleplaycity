local Game = require("games.linden")
local Scene = require("engine.client.scene")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local output = arg[3] or "build/alleys"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Hofgassen", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local player = Game.spawn(1, "Gast")
local count = 0
local probe = require("tests.alley_images")

-- Use a fixed eye and aim point on both sides of the comparison.
local function capture(name, x, z, h, tx, tz, th, fov, hour, weather)
    if arg[4] and arg[4] ~= name then return end
    local eye = {x = x, y = world:height(x, z) + h, z = z}
    local aim = {x = tx, y = world:height(tx, tz) + th, z = tz}
    local camera = {eye = eye, target = aim, yaw = math.atan2(tx - x, z - tz)}
    player.x, player.z = x, z
    style.fov = fov
    world.environment = Game.environment.preview(hour or 14, 0, weather)
    scene:update(player, {}, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    local function render(path)
        scene:render(player, {}, camera, 2)
        assert(window.screenshot(path))
        window.finish()
    end
    render(output .. "/" .. name .. ".png")
    if arg[2] ~= "before" then probe(name, output, camera, render) end
    count = count + 1
    print("PASS " .. name)
end

capture("kapitaenshof", 3189.7, -2064, 2.85, 3210, -2068.3, 0.18, 63, 13, {0.6,0.12,0.16,0.38})
capture("oststrand", 3201, -2061, 21, 3205, -2066, 0, 68)
capture("hofgasse", 3223, -2060.7, 1.68, 3197, -2066.1, 0.9, 60, 16)
capture("motel", 3124, -2094, 5.24, 3126.5, -2116, 1.74, 62)
capture("motel-eingang", 3116.4, -2103.6, 1.68, 3116, -2121.4, 1.48, 64)
capture("motel-stufen", 3126.6, -2106.15, 2.36, 3127, -2116.8, 1.85, 68, 19.2, {0.72,0.12,0.08,0.66})
capture("muehlgrund", 699.3, -1503.35, 2.91, 698.5, -1480, 0.61, 62)
capture("westend", -169, 178, 3.2, -176, 173.5, 0.67, 64)
capture("korn", 92, -20.5, 1.67, 87.6, -13.6, 0.42, 64)
capture("nordwall", -146, -162, 2.04, -166, -168, 0.83, 63)
capture("markt", -35.6, -106, 1.78, -31, -98.1, 0.5, 60)
capture("forst", -2874, -2766, 2.45, -2875, -2744, 0.45, 59)
capture("tannengrund", -2921, -2676, 2.39, -2919, -2696, 0.51, 61)
capture("saegewerk", -2857, -2668, 3.08, -2841, -2665, 0.6, 63)
capture("garten", 400, 3436, 5.37, 391, 3446, 0.31, 65)
capture("deich", 355.5, 3376, 2.48, 340, 3378.5, 0.51, 61)
capture("hofplatz", -3559, -717.2, 1.83, -3557.3, -721.4, 0.55, 62)
capture("hafen", 376, 3464, 2, 391.6, 3458, 0.65, 63)
capture("pass", -946, -4049, 2.8, -933, -4047, 0.74, 61)
capture("seehaus", 1303.6, -2390.3, 2.1, 1303.2, -2409, 0.75, 58)
capture("abend", 3189, -2064.4, 1.71, 3204, -2067.6, 0.51, 60, 19.25, {0.63,0.27,0.16,0.8})
assert(count > 0, "Unknown alley view")
