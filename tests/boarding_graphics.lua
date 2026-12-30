local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Doors = require("games.linden.vehicles.doors")
local Passage = require("games.linden.vehicles.passage")
local Swing = require("games.linden.vehicles.doors.swing")
local Zones = require("games.linden.vehicles.damage.zones")
local codes = require("games.linden.editor.templates").codes
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet
window.open(960, 600, "Lindenholm · Einsteigen", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
world.environment = Game.environment.preview(13)
local step, time = 1/30, 0

-- Let server and client run together, and take a picture at each of the given times.
local function film(name, car, me, from, to, moments)
    local x, z = Chassis.point(car, from[1], from[3])
    local u, v = Chassis.point(car, to[1], to[3])
    local camera = {eye = {x = x, y = car.y + from[2], z = z}, target = {x = u, y = car.y + to[2], z = v},
                    yaw = math.atan2(u - x, z - v)}
    style.fov = 42
    local elapsed, players = 0, {[me.id] = me}
    for _, moment in ipairs(moments) do
        while elapsed < moment do
            elapsed, time = elapsed + step, time + step
            fleet:settle(step)
            Passage.observe(fleet, players, step)
            Swing.step(fleet, step, false)
            scene:update(me, {me}, time, true)
        end
        scene:render(me, {me}, camera, time)
        window.finish()
        scene:render(me, {me}, camera, time)
        assert(window.screenshot(("build/boarding-%s-%03d.png"):format(name, moment * 100)))
        window.finish()
    end
end

local function present(kind)
    local car = fleet:add(60, kind, {x = 247, z = 16}, math.rad(-120))
    local spec = car.spec
    local side = kind == 9 and 1 or -1
    local me = Game.spawn(1, "Gast")
    me.state.look = codes[5]
    me.x, me.z = Chassis.point(car, side * (spec.halfWidth + 0.9), spec.seatZ + 0.9)
    me.yaw = car.yaw
    local size = spec.extent
    local from, to = {side * (size + 1.6), 1.9, -size * 0.75}, {side * 0.4, 0.95, spec.seatZ}
    local players = {[1] = me}
    film(kind .. "-stand", car, me, from, to, {0.1})
    assert(fleet:use(me, players) and me.state.car == 60)
    film(kind .. "-ein", car, me, from, to, {0.2, 0.45, 0.65, 0.8, 0.95, 1.1, 1.3, 2.4})
    if kind ~= 9 then
        car.dents = 6 * Zones.left
        Doors.write(car, 1, Doors.jammed)
        from[1], from[2], from[3] = 1.1 * size, 2.2, -1.25 * size
    end
    assert(fleet:use(me, players) and not me.state.car)
    film(kind .. "-aus", car, me, from, to, {0.2, 0.45, 0.65, 0.85, 1.1, 1.3, 1.6, 2, 3.4})
    fleet.list[60] = nil
end

for kind in (arg[3] or "2,6,9"):gmatch("%d+") do present(tonumber(kind)) end
print("PASS boarding graphics")
