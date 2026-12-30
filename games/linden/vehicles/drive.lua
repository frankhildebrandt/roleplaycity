local Chassis = require("games.linden.vehicles.chassis")
local Dynamics = require("games.linden.vehicles.dynamics")
local Impact = require("games.linden.vehicles.dynamics.impact")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local Upset = require("games.linden.vehicles.dynamics.upset")
local Ride = require("games.linden.vehicles.ride")
local cycle = require("games.linden.vehicles.cycles.drive")
local abs, max = math.abs, math.max
local rest = {right = 0, gas = 0, brake = true}
local Drive = {}

-- Protocol.readMove normalizes diagonals. Restore full pedal travel while steering. Without a word from the driver the
-- car brakes. The two modifier keys are the handbrake and the nitrous oxide.
local function read(move)
    if not move then return rest end
    local right, gas = move.right or move.x or 0, move.forward or -(move.z or 0)
    if right*right + gas*gas >= 0.999 then
        local scale = max(abs(right), abs(gas))
        right, gas = right / scale, gas / scale
    end
    return {right = right, gas = gas, hand = move.run or false, nitro = move.control or false}
end

-- The brake lamps show the foot on the pedal, not the loss of speed. Coasting, a slope, a speed limit, the handbrake and
-- a vehicle that waits without input keep them dark. A cycle has no handbrake of its own.
local function braking(car, input)
    local held = car.spec.cycle and input.hand
    return car.speed * input.gas < 0 or held or (input.brake and car.speed ~= 0) or false
end

local function advance(fleet, car, input, dt)
    local x, z, yaw, distance = Dynamics.step(fleet.world, car, input, dt)
    if not distance then return end
    Impact.move(fleet, car, x, z, yaw)
    car.wheel = Chassis.angle(car.wheel - distance / car.spec.radius)
    if not car.tumbling then Upset.watch(fleet.world, car, dt) end
end

-- One tick of a drive. The server and the forecast on the driver's own screen share it.
function Drive.tick(fleet, car, move, dt)
    local input = read(move)
    car.braking = braking(car, input)
    if car.spec.cycle then return cycle(fleet, car, input, dt) end
    Impact.loosen(car)
    if car.righting then return Tumble.right(fleet.world, car, dt) end
    if car.tumbling then return Tumble.step(fleet, car, input, dt) end
    advance(fleet, car, input, dt)
end

-- A longer interval runs in ticks of a sixtieth of a second.
function Drive.step(fleet, car, move, dt)
    local steps = max(1, math.ceil(dt * 60 - 1e-6))
    for _ = 1, steps do
        local last, x, z = car.speed, car.x, car.z
        Drive.tick(fleet, car, move, dt / steps)
        Ride.update(fleet.world, car, dt / steps, last)
        local renter = car.keeper
        if renter and renter.rental == car then
            local lease = renter.economy.lease
            lease.meters = lease.meters + math.sqrt((car.x - x)^2 + (car.z - z)^2)
        end
    end
end

return Drive
