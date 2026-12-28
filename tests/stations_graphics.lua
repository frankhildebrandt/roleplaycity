local Game = require("games.linden")
local Stations = require("games.linden.island.stations")
local Scene = require("engine.client.scene")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local Fleet = require("games.linden.vehicles")
local output = arg[3] or "build/tankstellen"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Fjordfunke", true)
window.limit(0)
assert(not window.visible())
local fonts = require("engine.client.fonts").new()
local scene = Scene.new(world, Style, fonts)
local player, count = Game.spawn(1, "Gast"), 0

-- Inspect the layered signs and floor paint for depth fighting over eight frames.
local function flicker(name, camera)
    local width, height = window.renderSize()
    local changes = require("tests.surface_changes").new(width, height)
    local path = output .. "/probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    for i = 1, 8 do
        for _, p in ipairs({camera.eye, camera.target}) do p.x, p.z = p.x+0.00005, p.z+0.00004 end
        scene:render(player, {}, camera, 2)
        assert(window.screenshot(path))
        window.finish()
        local stream = assert(io.open(path, "rb"))
        changes:sample(stream:read("*a"))
        stream:close()
        assert(os.remove(path))
    end
    local unstable = changes:count()
    print(("Flicker %s: %d / %d pixels"):format(name, unstable, width*height))
    assert(changes.peak > 0 and unstable < width*height/10000, "Unstable or empty image: " .. name)
end

local function capture(name, index, x, h, z, tx, th, tz, fov, hour, vehicles)
    if arg[4] and arg[4] ~= name then return end
    local site = Stations.list[index]
    local function point(a, y, b)
        local u, v = Stations.point(site, a, b)
        return {x = u, y = world:height(u,v)+y, z = v}
    end
    world.vehicles = Fleet.new(world)
    for kind, id in pairs(vehicles or {}) do
        local car, bay = world.vehicles.list[id], site.bays[kind]
        car.x, car.z, car.y, car.yaw = bay.x, bay.z, site.y, bay.yaw
    end
    local eye, target = point(x,h,z), point(tx,th,tz)
    local camera = {eye = eye, target = target, yaw = math.atan2(target.x-eye.x, eye.z-target.z)}
    player.x, player.z = eye.x, eye.z
    Style.fov = fov
    world.environment = Game.environment.preview(hour)
    scene:update(player, {}, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    scene:render(player, {}, camera, 2)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    flicker(name, camera)
    print("PASS " .. name)
    count = count+1
end

capture("nordwall", 1, -17,4.6,-24, 2.7,2.52,0, 49,15.4)
capture("anfahrt", 1, -16.3,1.56,87, -7,3.8,0, 29,16.3)
capture("abend", 2, -13.1,2.1,20.9, 2.7,2.95,0, 53,21)
capture("suedhafen", 3, 2.6,8.2,-28, 6,2.2,0, 50,12.4, {fuel=11, electric=23, service=12})
capture("kamm", 4, -16.9,1.52,32, -0.5,3.54,0, 44,17)
capture("tannengrund", 5, -12,2.2,-22, 3.5,2.77,0, 52,11.8)
capture("silbersee", 6, -23.9,12.8,31, 4.5,3.04,1, 49,15)
capture("oststrand", 7, 4.3,1.65,17.1, 4.9,2.7,0, 59,16.3)
capture("preise", 1, -12.7,1.65,9.4, -9,4.6,0, 51,17)
capture("zapfen", 4, 0.96,1.55,3.12, -3,1.32,0, 45,15)
capture("laden", 5, 6.35,1.64,-2.36, 3,1.45,0, 49,19.5)
capture("service", 3, 10.1,1.84,-7.3, 14.3,1.68,1.26, 54,14)
capture("stadtmotiv", 1, 15.8,1.58,-12, 17.4,2.08,-6.2, 45,10)
capture("kuestenmotiv", 3, 16.7,1.63,12.1, 17.4,2.1,6.2, 45,14)
capture("bergmotiv", 4, 17.6,1.79,-12, 17.4,2.07,-6.2, 45,14)
if not arg[4] or arg[4] == "karte" then
    local map = require("games.linden.map").new(fonts)
    player.x, player.z = 0, 6
    map:open(player)
    map.cx, map.cz, map.zoom = -128, -154, 6
    window.begin()
    overlay.clear(0x183b49)
    map:render(player, 0)
    assert(window.screenshot(output .. "/karte.png"))
    window.finish()
    print("PASS karte")
    count = count+1
end
assert(count > 0, "Unknown station view")
