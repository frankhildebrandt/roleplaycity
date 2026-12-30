local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Doors = require("games.linden.vehicles.doors")
local Swing = require("games.linden.vehicles.doors.swing")
local Zones = require("games.linden.vehicles.damage.zones")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet
window.open(1280, 800, "Lindenholm · Autotüren", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
world.environment = Game.environment.preview(13)
local me = Game.spawn(1, "Gast")
me.x, me.z = 240, 30
local time = 0

-- Look from one point in the frame of the car to another.
local function shot(name, car, from, to, fov)
    local x, z = Chassis.point(car, from[1], from[3])
    local u, v = Chassis.point(car, to[1], to[3])
    local camera = {eye = {x = x, y = car.y + from[2], z = z}, target = {x = u, y = car.y + to[2], z = v},
                    yaw = math.atan2(u - x, z - v)}
    style.fov = fov
    for _ = 1, 2 do
        time = time + 0.4
        scene:update(me, {me}, time, true)
        scene:render(me, {me}, camera, time)
        window.finish()
    end
    scene:render(me, {me}, camera, time)
    assert(window.screenshot("build/doors-" .. name .. ".png"))
    window.finish()
end

-- How long the first frame with an open door takes longer than the next one, in milliseconds.
local function cost(car)
    local spent = {}
    for i = 1, 3 do
        if i == 2 then car.swing = {[1] = {time = 1, room = 1}} end
        local x, z = Chassis.point(car, -4, -2)
        local camera = {eye = {x = x, y = car.y + 1.7, z = z}, target = {x = car.x, y = car.y + 0.8, z = car.z},
                        yaw = math.atan2(car.x - x, z - car.z)}
        for _ = 1, i == 2 and 1 or 5 do
            local start = clock.now()
            scene:render(me, {me}, camera, time)
            spent[i] = (clock.now() - start) * 1000
            window.finish()
        end
    end
    print(("%-16s first opening %.1f ms, frame %.1f ms, with an open door %.1f ms"):format(car.spec.name, spent[2], spent[1], spent[3]))
end

local function present(kind)
    local car = fleet:add(60, kind, {x = 247, z = 16}, math.rad(kind == 8 and -100 or kind == 9 and 60 or -120))
    local spec, size, high = car.spec, car.spec.extent, car.spec.height
    local count = #Doors.of(spec)
    if count == 0 then fleet.list[60] = nil return end
    cost(car)
    car.swing = {}
    for id = 1, count do Doors.write(car, id, Doors.open) car.swing[id] = {time = 1, room = 1} end
    shot(kind .. "-vorn", car, {size * 1.5, high * 0.95 + 0.3, -size * 1.0}, {0, high * 0.45, 0.1}, 40)
    shot(kind .. "-seite", car, {size * 1.1, high * 0.8, size * 0.9}, {0, high * 0.42, -0.1}, 45)
    car.dents, car.damage, car.shown = 10 * Zones.left, 0.5, car.doors
    shot(kind .. "-delle", car, {-size * 1.3, high * 0.95 + 0.3, -size * 1.1}, {0, high * 0.42, 0}, 42)
    Doors.write(car, 1, Doors.gone)
    for _ = 1, 24 do Swing.step(fleet, 1/60, false) end
    shot(kind .. "-flug", car, {-size * 1.6, high * 0.95 + 0.3, -size * 1.3}, {-0.6, high * 0.35, 0}, 46)
    for _ = 1, 200 do Swing.step(fleet, 1/60, false) end
    shot(kind .. "-ab", car, {-size * 1.6, high * 0.95 + 0.3, -size * 1.3}, {-0.6, high * 0.35, 0}, 46)
    fleet.list[60] = nil
end

for kind in (arg[3] or "1,2,3,4,5,6,7,8,9,10,11,16"):gmatch("%d+") do present(tonumber(kind)) end
print("PASS doors graphics")
