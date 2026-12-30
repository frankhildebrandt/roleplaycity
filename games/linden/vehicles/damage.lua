local Zones = require("games.linden.vehicles.damage.zones")
local Damage = {}
local parking, epsilon = 2.5, 1e-9

local function referenceMass(car)
    return car.spec and car.spec.cycle and 140 or 1350
end

-- A bicycle frame and a scooter fork fail sooner than a motorbike or a car body.
local function barrierSpeed(spec)
    if not spec or not spec.cycle then return 15 end
    if spec.crank then return 6 end
    return spec.electric and 5 or 10
end

-- Scale the crush budget mostly with vehicle mass. Part of the structure is shared across sizes.
local function absorb(car, zone, mass, joules)
    local damage = car.damage or 0
    if damage >= 1 then
        car.speed = 0
        return false
    end
    local speed = barrierSpeed(car.spec)
    local capacity = 0.5 * (0.8*mass + 0.2*referenceMass(car)) * (speed^2 - parking^2)
    local loss = joules / capacity
    Zones.add(car, zone, loss)
    car.damage = damage + loss
    if car.damage >= 1-epsilon then car.damage, car.speed = 1, 0 end
    return true
end

-- Split the lost normal kinetic energy in the centre-of-mass frame. A wall has infinite mass.
function Damage.impact(car, hit, speed, mass, otherMass)
    if not hit or hit.spent then return false, false end
    local other = hit.other
    local forward, zone = Zones.project(car, hit.nx, hit.nz)
    local approach, opposite = 0
    if other then
        local facing
        facing, opposite = Zones.project(other, -hit.nx, -hit.nz)
        approach = facing * other.speed
        otherMass = otherMass or referenceMass(other)
    end
    local closing = forward * speed + approach
    if closing <= parking+epsilon then return false, false end
    hit.spent = true
    car.speed = 0
    mass = mass or referenceMass(car)
    local reduced = other and mass * otherMass / (mass + otherMass) or mass
    local energy = 0.5 * reduced * (closing^2 - parking^2)
    if hit.cushionJoules then
        energy = energy - math.min(energy * 0.6, hit.cushionJoules)
    end
    local changed = absorb(car, zone, mass, energy * reduced / mass)
    if not other then return changed, false end
    if approach > epsilon then other.speed = 0 end
    return changed, absorb(other, opposite, otherMass, energy * reduced / otherMass)
end

function Damage.repair(car)
    car.damage, car.dents = 0, 0
end

function Damage.draw(renderer, car, pitch, roll, level, shadow)
    if (car.dents or 0) == 0 or level == 2 then return end
    require("games.linden.vehicles.damage.render")(renderer, car, pitch, roll, level, shadow)
end

return Damage
