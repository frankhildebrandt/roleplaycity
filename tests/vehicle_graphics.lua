local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Motion = require("games.linden.character.motion")
local sole = require("games.linden.character.animation.soles")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local world = require("engine.world").new(Game.layout)
local fleet = Fleet.new(world)
world.vehicles = fleet
local car = fleet.list[1]
local player = Game.spawn(1, "Gast")
player.state.look = require("games.linden.editor.templates").codes[5]
player.x, player.z = Chassis.point(car, -1.48, 0)
local actors = {player}
assert(fleet:use(player, actors))

-- Measure actual knuckle positions across both skeletons and all nine character heights.
local function contacts(motion, side, sign)
    local p = motion.pose
    local joint = "middle_01_" .. side
    local x, y, z = p:point(joint, p:pivot(joint))
    local angle = 0.19 - sign*car.steer*0.85
    local dx = x*motion.scale - sign*0.168*math.cos(angle)
    local dy = y*motion.scale + motion.offset - Chassis.steeringY - 0.158*math.sin(angle)
    local dz = z*motion.scale + Chassis.seatZ - Chassis.steeringZ + 0.057*math.sin(angle)
    local foot = "foot_" .. side
    local _, ankle = p:point(foot, p:pivot(foot))
    assert(ankle*motion.scale + motion.offset > 0.21, "Foot below the floor pan")
    local qx, qy, qz, qw = p:orientation(foot)
    assert(2*(qw*qx - qy*qz) > math.sin(-0.85), "Overextended ankle at the pedal")
    local i = sign == -1 and 1 or 2
    local _, heel, _, _, ball = motion.gait.feet[i]:contacts(p, motion.gait.legs[i])
    assert(heel*motion.scale + motion.offset > 0.125 and ball > heel, "Shoe left the footwell")
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end

local worst, grips = 0, 0
for body, name in ipairs({"male", "female"}) do
    local rig = Rig.new("assets/characters/" .. name .. ".glb")
    for height = 1, 9 do
        for _, cut in ipairs({0, 1, 29, 46}) do
            local motion = Motion.new(rig:pose(), body, height, nil, sole(body, cut))
            for i = -2, 2 do
                car.steer = i*0.31
                motion:apply(player, 0)
                fleet:pose(player, motion)
                worst = math.max(worst, contacts(motion, "l", -1), contacts(motion, "r", 1))
                grips = grips + 2
            end
        end
    end
end
assert(worst < 0.04, "Driver lost the steering wheel")

-- Run the real scene and avatar hooks without starting a client, voice device or server.
window.open(1200, 780, "Lindenholm · Autos", true)
window.limit(0)
assert(not window.visible())
local style = setmetatable({}, {__index = Style})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0
local function capture(name, u, h, v, tx, ty, tz, fov, inside)
    time = time + 1
    local x, z = Chassis.point(car, u, v)
    local a, b = Chassis.point(car, tx, tz)
    local camera = {
        eye = {x = x, y = car.y+h, z = z}, target = {x = a, y = car.y+ty, z = b},
        yaw = math.atan2(a-x, z-b), inside = inside,
    }
    style.fov = fov
    scene:update(player, actors, time, true)
    assert(contacts(scene.avatars[1].motion, "l", -1) < 0.05, "Avatar missed the driver's seat")
    scene:render(player, actors, camera, time)
    assert(fleet.meshes and fleet.meshes.wheel, "Vehicle meshes absent from the scene")
    assert(window.screenshot("build/vehicle-" .. name .. ".png"))
    window.finish()
end

world.environment = Game.environment.preview(14)
car.steer = -0.42
capture("kai", -2.35, 1.60, -5.7, 0, 0.8, -0.25, 30)
fleet:step(player, {x = 0, z = 0}, 0.2)
fleet:step(player, {x = -1, z = -1}, 0.9)
fleet:step(player, {x = 0, z = -1}, 10/60)
fleet:step(player, {x = 1, z = -1}, 36/60)
fleet:step(player, {x = 0, z = -1}, 1)
assert(car.speed > 10 and car.damage == 0)
capture("cockpit", -0.39, 1.28, -0.08, -0.39, 1.02, -1.5, 70, true)
capture("fahrt", -3.1, 1.62, 4.8, 0, 0.8, 0.25, 36)
world.environment = Game.environment.preview(23, 0, {0.4, 0, 0.1, 0.6})
capture("nacht", 0.42, 3.2, 6.4, 0, 1.05, -2, 51)
print(("PASS vehicle graphics | %d grips, maximum offset %.1f mm"):format(grips, worst*1000))
