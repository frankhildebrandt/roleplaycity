local Game = require("games.linden")
local Scene = require("engine.client.scene")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
-- Nobody rents a garage here, so all of them stand open.
require("games.linden.tenancy.boxes").each(function(unit) world.open[unit.door] = true end)
world.vehicles = require("games.linden.vehicles").new(world)
local output = arg[3] or "build/gardens"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Höfe und Gärten", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local player, actors = Game.spawn(1, "Gast"), {}
local shots = 0

-- Compare the same camera twice, changing only two existing vehicles in this local test world.
local function occupied(camera)
    local path = output .. "/vehicles-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local function frame()
        scene:render(player, actors, camera, 2)
        assert(window.screenshot(path))
        window.finish()
        local file = assert(io.open(path, "rb"))
        local pixels = file:read("*a")
        file:close()
        assert(os.remove(path))
        return pixels
    end
    local previous = frame()
    local fleet = world.vehicles
    local function park(car, x)
        car.x, car.z, car.yaw = x, -227.21, 0
        car.y = world:height(car.x,car.z)
        assert(not require("games.linden.vehicles.collision").blocked(fleet,car,car.x,car.y,car.z,car.yaw))
        local full = frame()
        assert(#previous == #full and #full > 0)
        local changed = 0
        for i = 2, #full, 4 do
            if math.abs(full:byte(i)-previous:byte(i)) > 12 then changed = changed+1 end
        end
        assert(changed > #full/4*0.01, "Parked vehicle is hidden")
        previous = full
    end
    local pickup
    for _, car in ipairs(fleet.list) do if car.kind == 6 then pickup = car end end
    park(assert(pickup), 71.4)
    park(fleet.list[1], 75.6)
end

-- Fixed eye positions also work on the unmodified map for side-by-side comparisons.
local function shot(name, x, z, tx, tz, aim, eye, fov, hour)
    if arg[4] and arg[4] ~= name then return end
    local camera = {
        eye = {x = x, y = world:height(x,z) + (eye or 1.68), z = z},
        target = {x = tx, y = world:height(tx,tz) + aim, z = tz},
        yaw = math.atan2(tx-x,z-tz),
    }
    player.x, player.z = x, z
    style.fov = fov or 62
    world.environment = Game.environment.preview(hour or 14, 0)
    scene:update(player, actors, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    if name == "eingeparkt" then occupied(camera) end
    scene:render(player, actors, camera, 2)
    local path = output .. "/" .. name .. ".png"
    assert(not window.visible() and window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    assert(file:read(8) == "\137PNG\r\n\26\n" and file:seek("end") > 20000)
    file:close()
    shots = shots + 1
    print("PASS " .. name)
end

shot("kapitaenshof", 3189.7, -2064, 3212, -2064, 0.6, 2.25, 68)
shot("rosen", 3188.4, -2065.4, 3200, -2061.7, 1.15, 1.61, 58, 11)
shot("seestrasse", 3027, -2089, 3044, -2101, 2.12)
shot("fischerweg", -3434, -701.3, -3414, -708.2, 1.37)
shot("hofmauer", 391.3, 3383.1, 398, 3376, 1.14, 1.62, 63, 16)
shot("osterallee", 209.56, 24.9, 215.3, 54.45, 1.94, 1.68, 61, 13)
shot("rosenkamp", -175.67, 129.43, -150.16, 136.54, 2.8, 1.63, 63, 10)
shot("hinterhof", -176.42, -134.48, -153.72, -138.78, 1.68, 1.65, 63, 13)
shot("zollhof", 58.2, -211.17, 69, -224.6, 1.42, 1.74, 54, 15)
shot("werkstatt", 66.47, -220.58, 67.21, -229.3, 1.15, 1.61, 61, 12)
shot("siel", -3426.34, -702.21, -3412.58, -708.16, 1.12, 1.65, 55, 10)
shot("holzgarage", 3034.8, -2090.75, 3040.04, -2099.23, 1.65, 1.69, 57, 13)
shot("rosenhof", 143.58, 126.26, 150.16, 117.36, 1.37, 1.6, 65, 14)
shot("marsch", 869.83, 1483.23, 880.54, 1479.67, 1.66, 1.63, 64, 11)
shot("nordkap", -960.7, -6509.48, -971.16, -6498.43, 1.64, 1.68, 61, 12)
shot("nordwall", -79.87, -212.51, -82.6, -225.74, 1.47, 1.56, 61, 13)
shot("tannenpass", -922.51, -3988.22, -933.84, -3979.59, 1.48, 1.82, 61, 12)
shot("westermarsch", -1298.67, 1550.14, -1289.57, 1555.77, 1.46, 1.67, 63, 14)
shot("abend", 207.36, 171.98, 219.18, 187.02, 1.4, 1.6, 63, 18.6)
shot("eingeparkt", 73.96, -217.34, 72.41, -226.14, 1.13, 1.67, 59, 12)
assert(shots > 0, "Unknown garden view")
