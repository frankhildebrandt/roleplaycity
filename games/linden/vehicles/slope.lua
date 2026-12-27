local Chassis = require("games.linden.vehicles.chassis")
local axle, track = Chassis.axle, Chassis.track

-- Share the same road plane between the driver, wheels, shadow, reflection and colour pass.
return function(fleet, car)
    if not fleet.slopes then fleet.slopes = {} end
    local plane = fleet.slopes[car.id]
    if not plane then
        plane = {}
        fleet.slopes[car.id] = plane
    end
    if car.x ~= plane.x or car.z ~= plane.z or car.yaw ~= plane.yaw then
        local world = fleet.world
        local left = world:height(Chassis.point(car, -track, 0))
        local right = world:height(Chassis.point(car, track, 0))
        local front = world:height(Chassis.point(car, 0, -axle))
        local back = world:height(Chassis.point(car, 0, axle))
        plane.x, plane.z, plane.yaw = car.x, car.z, car.yaw
        plane.pitch = math.atan((front - back) / (2 * axle))
        plane.roll = math.atan((right - left) / (2 * track))
    end
    return plane.pitch, plane.roll
end
