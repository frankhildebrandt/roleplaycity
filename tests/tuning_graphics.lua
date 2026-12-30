local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Tuning = require("games.linden.vehicles.tuning")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet
local p = Game.spawn(1, "Gast")
local actors = {p}
p.state.look = require("games.linden.editor.templates").codes[5]
window.open(1280, 800, "Lindenholm · Tuning", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0

-- Look at a car from an angle round its middle, counted from the nose.
local function shot(name, car, angle, height, distance, fov, seen)
    time = time + 1
    local yaw = car.yaw + math.rad(angle)
    local x, z = car.x - math.sin(yaw) * distance, car.z - math.cos(yaw) * distance
    local y = car.y + (seen or 0.62)
    local camera = {eye = {x = x, y = car.y + height, z = z}, target = {x = car.x, y = y, z = car.z},
                    yaw = math.atan2(car.x - x, z - car.z)}
    style.fov = fov
    for _ = 1, 3 do
        time = time + 0.05
        scene:update(p, actors, time, true)
        scene:render(p, actors, camera, time)
        window.finish()
    end
    scene:render(p, actors, camera, time)
    assert(window.screenshot("build/tuning-" .. name .. ".png"))
    window.finish()
end

local looks = {
    serie = {},
    getunt = {spoiler = 4, kit = 2, exhaust = 3, strut = 2, glow = 8, pulse = 1, rim = 2, charger = 2, nitro = 1},
}

local function tuned(car, look)
    local fit = Tuning.decode(car.spec, Tuning.stock)
    for key, value in pairs(look) do
        if Tuning.takes(car.spec, key) then fit[key] = value end
    end
    Tuning.apply(car, Tuning.encode(fit))
end

local function present(id, kind, hour)
    local car = fleet:add(id, kind, {x = 252, z = 12}, math.rad(-120))
    world.environment = Game.environment.preview(hour)
    p.x, p.z = Chassis.point(car, -car.spec.halfWidth - 0.47, car.spec.seatZ)
    assert(fleet:use(p, actors) and p.state.car == id)
    for name, look in pairs(looks) do
        tuned(car, look)
        local label = kind .. "-" .. name
        local size = car.spec.extent
        shot(label .. "-vorn", car, 38, 1.7, size * 2.7, 38)
        shot(label .. "-hinten", car, 142, 1.6, size * 2.7, 38)
        shot(label .. "-seite", car, 90, 1.1, size * 2.7, 40)
    end
    fleet:leave(p)
    fleet.list[id] = nil
end

local hour = tonumber(arg[4]) or 14
for kind in (arg[3] or "16,3"):gmatch("%d+") do present(60 + tonumber(kind), tonumber(kind), hour) end
print("PASS tuning graphics")
