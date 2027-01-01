local Chassis = {
    halfWidth = 1.035, halfLength = 2.04, height = 1.64,
    axle = 1.23, track = 0.765, radius = 0.325,
    seatX = -0.39, seatY = 0, seatZ = -0.08,
    name = "Lindenkai 4", category = "Stadtwagen",
    stripeX = 0.89, stripeY = 0.49, stripeZ = 0, stripeLength = 1.62,
    roofY = 1.613, roofZ = 0.35, lightX = 0.612, lightY = 0.622, lightZ = -1.87,
    tailX = 0.638, tailY = 0.7085, tailZ = 1.896, third = {1.452,1.372,0.34,0.024},
    plateY = 0.272, plateRear = 0.672, frontZ = -1.93, rearZ = 1.904,
    indicators = {{0.6375,0.4,-1.97,0.105,0.038}, {0.683,0.619,1.898,0.09,0.06}},
    signs = {{0, 0.619, -1.908, 0.075}, {0, 0.845, 1.88, 0.075, 0.16}},
    steeringY = 0.955, steeringZ = -0.53, rake = -0.35,
    coach = require("games.linden.vehicles.coachwork.models.lindenkai"),
    paints = {0x168083, 0xcc5032, 0xeaa53d, 0x415b9a},
}

-- Share the player's frame. Local +X is right and the bonnet points towards -Z.
function Chassis.point(car, x, z)
    local c, s = math.cos(car.yaw), math.sin(car.yaw)
    return car.x + x*c + z*s, car.z - x*s + z*c
end

function Chassis.angle(radians)
    return (radians + math.pi) % (2 * math.pi) - math.pi
end

function Chassis.lock(speed)
    return 0.62 / (1 + (speed/6)^2)
end

-- Road height remains authoritative for movement, collisions and snapshots. Shorter springs lower the body.
function Chassis.bodyY(car)
    return (car.suspension and car.suspension.y or car.y) - (car.drop or 0)
end

-- Match the renderer's roll, pitch and yaw order on sloping roads.
function Chassis.turn(pitch, roll, x, y, z)
    local c, s = math.cos(roll), math.sin(roll)
    x, y = x*c - y*s, x*s + y*c
    c, s = math.cos(pitch), math.sin(pitch)
    return x, y*c - z*s, y*s + z*c
end

function Chassis.mount(car, pitch, roll, x, y, z)
    x, y, z = Chassis.turn(pitch, roll, x, y, z)
    x, z = Chassis.point(car, x, z)
    return x, Chassis.bodyY(car) + y, z
end

-- Each side stores the front strut before the rear. A cycle has just one pair.
function Chassis.wheel(car, x, z)
    local s = car.suspension
    return s and s.wheels[(x > 0 and 3 or 1) + (z > 0 and 1 or 0)]
end

-- The height of a contact patch in the frame of the body.
function Chassis.tread(car, wheel)
    return (wheel and wheel.travel or 0) + (car.drop or 0)
end

function Chassis.hub(car, pitch, roll, x, z)
    local height = (car.spec or Chassis).radius + Chassis.tread(car, Chassis.wheel(car, x, z))
    return Chassis.mount(car, pitch, roll, x, height, z)
end

-- Compose the local X hinge after the car's roll. The renderer takes Y-X-Z Euler angles.
function Chassis.swing(yaw, pitch, roll, angle)
    if roll == 0 or angle == 0 then return yaw, pitch+angle, roll end
    local cp, sp, cr, sr = math.cos(pitch), math.sin(pitch), math.cos(roll), math.sin(roll)
    local c, s = math.cos(angle), math.sin(angle)
    return yaw + math.atan2(sr*s, cp*c-sp*cr*s),
           math.asin(math.max(-1, math.min(1, cp*cr*s+sp*c))),
           math.atan2(cp*sr, cp*cr*c-sp*s)
end

return Chassis
