local Chassis = require("games.linden.vehicles.chassis")
local slope = require("games.linden.vehicles.slope")
local max = math.max
local seconds = {tyre = 240, floor = 2}

-- Grass below the floor bends as low as the car needs it, so none of it reaches the seats. Cycles have no floor.
local function floor(stamps, track, car, spec)
    if spec.cycle then return end
    local radius = spec.halfWidth
    local ax, az = Chassis.point(car, 0, spec.halfLength - radius)
    local bx, bz = Chassis.point(car, 0, radius - spec.halfLength)
    stamps:rest(track, "floor", ax, az, bx, bz, 1.12 * radius, 0.75, seconds.floor, true)
end

-- Two wheels follow the same line, so the rear one alone leaves the track. It ends where the wheel stands.
local function wheel(stamps, track, slot, x, z, radius, lasting)
    local last = track[slot]
    stamps:press(last and last.x or x, last and last.z or z, x, z, radius, 1)
    if not lasting or last and (x - last.x)^2 + (z - last.z)^2 < 1 then return end
    if last and (x - last.x)^2 + (z - last.z)^2 < 36 then
        stamps:trace(last.x, last.z, x, z, radius, 1, seconds.tyre)
    end
    track[slot] = {x = x, z = z}
end

return function(stamps, track, fleet, car)
    local spec = car.spec or Chassis
    local pitch, bank = slope(fleet, car)
    local radius = max(0.16, 0.8 * spec.radius)
    for side = spec.cycle and 1 or -1, 1, 2 do
        for axle = -1, 1, 2 do
            local x, _, z = Chassis.hub(car, pitch, bank, spec.cycle and 0 or side * spec.track, spec.axle * axle)
            wheel(stamps, track, side * (axle + 3), x, z, radius, axle == 1)
        end
    end
    floor(stamps, track, car, spec)
end
