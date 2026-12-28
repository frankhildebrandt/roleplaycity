local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Fleet = require("games.linden.vehicles")
local world = require("engine.world").new(Game.layout)
world.vehicles = Fleet.new(world)
local output = arg[3] or "build/strassen"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Straßen", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player = Game.spawn(1, "Gast")
local actors, rendered = {}, 0
local probe = require("tests.street_images")

-- Render actual cells, surrounding buildings and parked vehicles without a client session.
local function capture(name, x, z, h, tx, tz, th, fov, hour, weather)
    if arg[4] and arg[4] ~= name then return end
    local eye = {x = x, y = world:height(x, z) + h, z = z}
    local aim = {x = tx, y = world:height(tx, tz) + th, z = tz}
    local camera = {eye = eye, target = aim, yaw = math.atan2(tx - x, z - tz)}
    player.x, player.z = x, z
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 14, 0, weather)
    scene:update(player, actors, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    local function render(path)
        scene:render(player, actors, camera, 2)
        assert(window.screenshot(path))
        window.finish()
    end
    render(output .. "/" .. name .. ".png")
    probe(name, output, camera, render)
    rendered = rendered + 1
    print("PASS " .. name)
end

if arg[2] == "neighbours" then
    capture("markt-tag", -39, -113, 1.68, -16, -123, 3.8, 56)
    capture("sitzplatz", 16.9, -113.4, 1.65, 20.25, -117, 1.31, 47)
    capture("lindenkai", -1.5, 11.6, 1.65, 7.15, 5.2, 3.12, 57, 15.6)
    capture("markt-abend", 25, -112.5, 1.7, -12, -123, 3.5, 58, 19.8)
    capture("westhafen", -3555, -698, 1.6, -3538, -685, 3.5, 60)
    capture("seestrasse", 3150, -2091, 1.61, 3175, -2105, 3.5, 59, 10.1)
    capture("osterallee", 213, 42, 1.67, 222, 67, 3, 57, 14)
    capture("forst", -2898.5, -2490, 1.65, -2904, -2511, 4.25, 55, 10.1)
    capture("forstweg", -2898.5, -2514, 1.65, -2885, -2520, 4.75, 58, 14)
    capture("waldsaum", -2898.5, -2490, 2.4, -2958, -2510, 8, 41, 15.6)
    assert(rendered > 0, "Unknown neighbourhood view")
    return
end

capture("stadtring", -109.8, -161.5, 1.65, -106.9, -140, 0.62, 53)
capture("insel", -103.8, -132.4, 8.2, -106.7, -143, 0, 52, 10)
capture("querung", -106.95, -141.5, 10.1, -106.95, -143, 0, 53, 14)
capture("markt", -3.8, -37.65, 1.65, 9.5, -48, 1.1, 56)
capture("klinik", -131.7, -106.5, 1.68, -141, -115.9, 1.1, 57)
capture("lindenkai", 32, 13.95, 1.62, 12, 9.5, 0.85, 53)
capture("wache", 125, -38, 2, 145, -45, 0.9, 54)
capture("allee", 109.2, 67, 1.56, 107, 121, 1.5, 51, 16)
capture("westhafen", -3563, -698.4, 1.7, -3530, -702, 0.9, 47, 11)
capture("suedspeicher", 429, 3513, 5.5, 421.8, 3500, 0.35, 54, 15)
capture("kaiweg", 347, 3474.5, 1.65, 329, 3466, 0.86, 51)
capture("oststrand", 3126, -2094.6, 1.63, 3150, -2088, 0.6, 53, 10)
capture("landwache", 684, -1491, 1.7, 673, -1476, 0.87, 52)
capture("einfahrt", -255, 16, 1.72, -263, 6, 0.6, 57, 14)
capture("kreuzung", -98, -32, 12.2, -108, -42, 0.15, 58)
capture("einmuendung", -42, -50, 9.2, -49, -42, 0.15, 58)
capture("abend", 35, 14.2, 1.64, 15, 8.3, 0.7, 51, 20.25, {0.73, 0.11, 0.18, 0.87})
capture("stadtecke", -201.4, -194, 9.2, -192, -186, 0.15, 58)
capture("marktgasse", -51, -98, 9.2, -48, -90, 0.15, 54)
assert(rendered > 0, "Unknown street view: " .. tostring(arg[4]))
