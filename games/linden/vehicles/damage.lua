local Feel = require("games.linden.vehicles.dynamics.feel")
local Zones = require("games.linden.vehicles.damage.zones")
local Damage = {}
local parking, epsilon = 2.5, 1e-9

local function referenceMass(car)
    return car.spec and car.spec.cycle and 140 or 1350
end

-- A bicycle frame and a scooter fork fail sooner than a motorbike or a car body.
local function barrierSpeed(spec)
    if not spec or not spec.cycle then return Feel.durability end
    if spec.crank then return 6 end
    return spec.electric and 5 or 14
end

-- Scale the crush budget mostly with vehicle mass. Part of the structure is shared across sizes.
local function absorb(car, zone, mass, joules)
    local damage = car.damage or 0
    if damage >= 1 then return false end
    local speed = barrierSpeed(car.spec)
    local capacity = 0.5 * (0.8*mass + 0.2*referenceMass(car)) * (speed^2 - parking^2)
    local loss = joules / capacity
    Zones.add(car, zone, loss)
    car.damage = damage + loss
    if car.damage >= 1-epsilon then car.damage = 1 end
    return true
end

-- Crush both bodies with the energy that the contact takes out of their motion. Closing is the speed along the normal.
-- Effective is the mass that meets there. It is smaller than the car for a hit off its centre, which turns it instead.
function Damage.impact(car, hit, closing, effective, mass, otherMass)
    if not hit or hit.spent or closing <= parking+epsilon then return false, false end
    hit.spent = true
    local other = hit.other
    mass = mass or referenceMass(car)
    otherMass = other and (otherMass or referenceMass(other))
    local reduced = other and mass * otherMass / (mass + otherMass) or mass
    local energy = 0.5 * math.min(reduced, effective or reduced) * (closing^2 - parking^2)
    if hit.cushionJoules then
        energy = energy - math.min(energy * 0.6, hit.cushionJoules)
    end
    local changed = absorb(car, Zones.facing(car, hit.nx, hit.nz), mass, energy * reduced / mass)
    if not other then return changed, false end
    return changed, absorb(other, Zones.facing(other, -hit.nx, -hit.nz), otherMass, energy * reduced / otherMass)
end

-- The ground takes this energy out of a falling body.
function Damage.blow(car, zone, mass, joules)
    return absorb(car, zone, mass, joules)
end

function Damage.repair(car)
    car.damage, car.dents, car.doors = 0, 0, 0
end

function Damage.draw(renderer, car, pitch, roll, level, shadow)
    if (car.dents or 0) == 0 or level == 2 then return end
    require("games.linden.vehicles.damage.render")(renderer, car, pitch, roll, level, shadow)
end

return Damage
