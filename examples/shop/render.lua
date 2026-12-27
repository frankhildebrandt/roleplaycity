-- This test entry point runs under build/shop/<temporary directory>.
package.path = "../../../?.lua;../../../?/init.lua"
local Game = require("games.shop")
local Client = require("engine.client")
local client = Client.new(Game, {name = "Kamera", slot = 0, hidden = true})
local scene, camera = client.scene, client.camera
local origin = Game.entrance
local height = client.world:height(origin.x, origin.z)
local actors = {}
local requested = {}
for _, name in ipairs(arg) do requested[name] = true end

local function point(x, y, z)
    return {x = origin.x + x, y = height + y, z = origin.z + z}
end

local function capture(name, eye, target, fov)
    if #arg > 0 and not requested[name] then return end
    local suffix = "../screens/" .. name .. ".png"
    scene.style.fov = fov
    camera.eye, camera.target = eye, target
    camera.yaw = math.atan2(target.x - eye.x, eye.z - target.z)
    scene:update(eye, actors, 1, true)
    scene:render(eye, actors, camera, 1)
    assert(window.screenshot(suffix))
    window.finish()
    print("Rendered " .. suffix)
end

window.resize(1600, 1000)
capture("laden", point(6.95, 3.61, 13.42), point(-.21, 2.44, -1.09), 35)
capture("front", point(-.6, 2.7, 12.8), point(0, 2.83, 0), 35)
capture("innen", point(0, 1.67, -.32), point(.2, 1.34, -6.6), 69)
capture("flur", point(0, 1.51, -10.29), point(0, 1.46, -13.38), 72)
capture("wegweiser", point(0, 1.57, -6.6), point(0, 1.88, -9.8), 50)
capture("buero", point(-1.943, 1.613, -10.386), point(-4.046, 1.295, -13.347), 64)
capture("schreibtisch", point(-3.22, 1.474, -12.64), point(-3.59, .991, -13.812), 51)
capture("wc", point(2.245, 1.52, -10.51), point(3.937, 1.085, -13.52), 65)
capture("hinten", point(-.75, 3.75, -24.24), point(0, 2.49, -10.61), 42)
capture("regal", point(-.37, 1.105, -3.76), point(-1.6, .984, -4.95), 52)
capture("kuehlung", point(-3.1, 1.35, -7.2), point(-3.01, 1.10, -9.3), 59)
capture("waren", point(-.97, 1.25, -5.34), point(-1.62, 1.2, -5.62), 41)
capture("obst", point(-2.39, 1.58, -2.67), point(-3.48, .834, -1.19), 49)
capture("kasse", point(1.76, 1.61, -.59), point(3.21, 1.01, -2.26), 42)
capture("fenster", point(-2.82, 1.54, 2.54), point(-3.55, .91, -1.29), 42)
capture("tresen", point(4.62, 1.54, -3.41), point(3.45, .987, -2.12), 40)

capture("eingang", point(-4.3, 1.63, 5.79), point(.2, 1.42, -.7), 45)
capture("gang", point(-1.04, 1.64, -2.04), point(1.48, 1.16, -5.52), 61)
capture("korbstation", point(-.27, 1.33, -1.94), point(-1.66, .72, -.83), 47)
capture("von_hinten", point(0, 1.83, -9.32), point(.01, 1.23, -4.46), 69)

local templates = require("games.linden.editor.templates")
local cashier = Game.spawn(1, "Nora")
local visitor = Game.spawn(2, "Karim")
cashier.state.look, visitor.state.look = templates.codes[2], templates.codes[3]
cashier.x, cashier.z = origin.x + 3, origin.z - 3.1
visitor.x, visitor.z, visitor.yaw = origin.x + 3.5, origin.z - 1.08, -0.159
actors = {cashier, visitor}
assert(Game.action(client.world, cashier, actors, "use") and cashier.state.sitting)
capture("verkauf", point(.96, 1.53, -.445), point(3.72, 1.135, -2.175), 48)
capture("kundschaft", point(-.455, 1.64, -1.49), point(3.81, 1.175, -2.461), 39)
capture("gespraech", point(1.295, 1.58, -3.105), point(3.735, 1.201, -2.255), 52)
capture("einkauf", point(.47, 1.62, -1.85), point(3.54, 1.06, -2.14), 46)
capture("hocker", point(5.18, 1.43, -4.65), point(3.65, .94, -2.67), 50)
capture("schaufenster", point(1.73, 1.71, 2.5), point(3.04, 1.12, -1.95), 39)
assert(Game.action(client.world, cashier, actors, "use"))
cashier.x, cashier.z = origin.x + 2.52, origin.z + 2.1
visitor.x, visitor.z = origin.x + 3.64, origin.z + 2.1
assert(Game.action(client.world, cashier, actors, "use") and cashier.state.sitting)
assert(Game.action(client.world, visitor, actors, "use") and visitor.state.sitting)
capture("bank", point(5.79, 1.58, 4.67), point(2.84, 1.19, .37), 44)

local clerk = Game.spawn(3, "Lina")
clerk.state.look = templates.codes[5]
clerk.x, clerk.z = origin.x - 3.55, origin.z - 11.96
actors = {[3] = clerk}
assert(Game.action(client.world, clerk, actors, "use") and clerk.state.sitting)
capture("bestellung", point(-1.85, 1.567, -11.83), point(-3.51, 1.129, -13.27), 57)
capture("ablage", point(-4.64, 1.5, -14.25), point(-3.23, 1.29, -11.54), 65)
