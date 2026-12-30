local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Seating = require("games.linden.vehicles.seating")
local Suspension = require("games.linden.vehicles.suspension")
local bays = require("games.linden.vehicles.parking")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles, world.environment = fleet, Game.environment.preview(14)
local player = Game.spawn(1, "Gast")
player.state.look = require("games.linden.editor.templates").codes[5]
local actors, style = {player}, setmetatable({}, {__index = Style})
window.open(1280, 800, "Lindenholm · Fahrwerk", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local car, time, mass, standalone

local function enter(id, kg)
    if car then
        assert(fleet:leave(player))
        local bay = bays[car.id]
        car.x, car.z, car.yaw = bay.x, bay.z, math.rad(bay.yaw)
        car.y, car.suspension = world:height(car.x, car.z), nil
    end
    car, mass, standalone = fleet.list[id], kg, false
    local entry = Seating.door(car, 1)
    player.x, player.z = Chassis.point(car, entry.side*(car.spec.halfWidth+0.47), entry.z)
    assert(fleet:use(player, actors) and player.state.car == id)
end

-- Use the fleet's own step when integrated. In the isolated suspension suite
-- derive the same inputs once from the actual change of speed and heading.
local function drive(frames, turn, brake)
    local move = {right = turn, forward = brake and 0 or 1, run = brake}
    for i = 1, frames do
        local v, yaw = car.speed, car.yaw
        assert(fleet:step(player, move, 1/60))
        if standalone or not car.suspension then
            standalone = true
            local side = -Chassis.angle(car.yaw-yaw)*30*(v+car.speed)
            Suspension.step(world, car, 1/60, mass, (car.speed-v)*60, side)
        end
    end
end

local function depart(id, kg)
    enter(id, kg)
    for i = 1, 240 do
        drive(1, 0)
        if car.z >= 8 then return end
    end
    error(car.spec.name .. " did not leave its bay")
end

-- Measure the finished skeleton against the tilted steering wheel in world space.
local function grip(motion, side, sign)
    local joint, pose = "middle_01_" .. side, motion.pose
    local x, y, z = pose:point(joint, pose:pivot(joint))
    local c, s, k = math.cos(car.yaw), math.sin(car.yaw), motion.scale
    x, y, z = motion.x+(x*c+z*s)*k, motion.ground+motion.offset+y*k, motion.z+(z*c-x*s)*k
    local a, spec, ride = 0.19-sign*car.steer*0.85, car.spec, car.suspension
    local u, h, v = Chassis.mount(car, ride.pitch, ride.roll, spec.seatX+sign*0.168*math.cos(a),
                                  spec.seatY+0.955+0.158*math.sin(a), spec.seatZ-0.45-0.057*math.sin(a))
    return math.sqrt((x-u)^2+(y-h)^2+(z-v)^2)
end

local function shot(name, side, height, distance, target, fov, focus)
    time, style.fov = (time or 0)+1, fov
    local x, z = Chassis.point(car, side, distance)
    local u, v = Chassis.point(car, focus and focus.x or 0, focus and focus.z or 0)
    local camera = {
        eye = {x = x, y = car.y+height, z = z}, target = {x = u, y = car.y+target, z = v},
        yaw = math.atan2(u-x, z-v),
    }
    local s = car.suspension
    local y, pitch, roll = s.y, s.pitch, s.roll
    scene:update(player, actors, time, true)
    local motion = scene.avatars[1].motion
    assert(motion.vehicle == car and motion.seated == 1 and car.speed > 0)
    if car.spec.cycle then assert(motion.eyeX and motion.eyeY and motion.eyeZ)
    else assert(math.max(grip(motion,"l",-1), grip(motion,"r",1)) < 0.04) end
    scene:render(player, actors, camera, time)
    assert(s.y == y and s.pitch == pitch and s.roll == roll)
    assert(window.screenshot("build/suspension-" .. name .. ".png"))
    window.finish()
    print(("%s | %.2f m/s | pitch %+.2f°, roll %+.2f°, hub %+.1f mm")
          :format(name, car.speed, math.deg(pitch), math.deg(roll), (y-car.y)*1000))
end

enter(1, 1190)
drive(60, -1)
drive(10, 0)
drive(42, 1)
shot("kurve", -3.2, 1.0, -5.2, 0.76, 33)
drive(6, 1)
drive(42, 0)
shot("anfahren", -4.4, 0.82, -0.75, 0.74, 41)
drive(18, 0, true)
assert(car.suspension.pitch < 0)
shot("bremsen", -4.4, 0.82, -0.75, 0.74, 41)

-- Approach the full-height kerb diagonally so only the right front tyre climbs it.
car.x, car.z, car.yaw, car.speed, car.steer = 9, 14, -1.85, 5, 0
car.y, car.suspension = world:height(car.x, car.z), nil
for i = 1, 60 do
    drive(1, 0)
    local wheels = car.suspension.wheels
    if wheels[3].ground-wheels[1].ground > 0.09 then break end
end
local wheels = car.suspension.wheels
assert(wheels[3].ground-wheels[4].ground > 0.09 and wheels[3].travel > wheels[4].travel)
shot("bordstein", 2.08, 0.57, -2.05, 0.49, 45, wheels[3])

depart(11, 8920)
drive(14, 0, true)
shot("bus", -8.1, 1.32, -3.2, 1.47, 42)

depart(12, 6480)
drive(18, 0, true)
shot("lkw", -7.6, 1.34, -4.5, 1.56, 38)

depart(20, 272)
drive(22, -1)
assert(car.suspension.roll > 0)
shot("motorrad", 3.6, 0.86, -2.7, 0.86, 33)
