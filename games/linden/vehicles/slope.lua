local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")

-- Read the simulated pose for every pass. Parked cars and previews share a cached road plane.
return function(fleet, car)
    if car.tumbling then return car.pitch, car.roll end
    local ride = car.suspension
    if ride then return ride.pitch, ride.roll end
    if not fleet.slopes then fleet.slopes = {} end
    local plane = fleet.slopes[car.id]
    if not plane then
        plane = {}
        fleet.slopes[car.id] = plane
    end
    if car.x ~= plane.x or car.y ~= plane.y or car.z ~= plane.z or car.yaw ~= plane.yaw then
        local world, spec = fleet.world, car.spec or Chassis
        local axle, track = spec.axle, math.max(0.16, spec.track)
        local left = Route.surface(world, car, Chassis.point(car, -track, 0))
        local right = Route.surface(world, car, Chassis.point(car, track, 0))
        local front = Route.surface(world, car, Chassis.point(car, 0, -axle))
        local back = Route.surface(world, car, Chassis.point(car, 0, axle))
        plane.x, plane.y, plane.z, plane.yaw = car.x, car.y, car.z, car.yaw
        plane.pitch = math.atan((front - back) / (2 * axle))
        plane.roll = math.atan((right - left) / (2 * track))
    end
    local lean = car.spec and car.spec.cycle and -0.49 * math.tanh(car.speed^2 * car.steer / 16) or 0
    return plane.pitch, plane.roll + lean
end
