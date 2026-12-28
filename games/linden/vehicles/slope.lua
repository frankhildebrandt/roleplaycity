local Chassis = require("games.linden.vehicles.chassis")

-- Read the simulated pose for every pass. Parked cars and previews share a cached road plane.
return function(fleet, car)
    local ride = car.suspension
    if ride then return ride.pitch, ride.roll end
    if not fleet.slopes then fleet.slopes = {} end
    local plane = fleet.slopes[car.id]
    if not plane then
        plane = {}
        fleet.slopes[car.id] = plane
    end
    if car.x ~= plane.x or car.z ~= plane.z or car.yaw ~= plane.yaw then
        local world, spec = fleet.world, car.spec or Chassis
        local axle, track = spec.axle, math.max(0.16, spec.track)
        local left = world:height(Chassis.point(car, -track, 0))
        local right = world:height(Chassis.point(car, track, 0))
        local front = world:height(Chassis.point(car, 0, -axle))
        local back = world:height(Chassis.point(car, 0, axle))
        plane.x, plane.z, plane.yaw = car.x, car.z, car.yaw
        plane.pitch = math.atan((front - back) / (2 * axle))
        plane.roll = math.atan((right - left) / (2 * track))
    end
    local lean = car.spec and car.spec.cycle and -0.49 * math.tanh(car.speed^2 * car.steer / 16) or 0
    return plane.pitch, plane.roll + lean
end
