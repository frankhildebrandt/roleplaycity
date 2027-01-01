local Feel = require("games.linden.vehicles.dynamics.feel")
local Power = require("games.linden.vehicles.power")
local abs, exp, max, min = math.abs, math.exp, math.max, math.min
local refill = 75      -- seconds until an empty bottle of nitrous oxide is full again
local Drivetrain = {}

-- A turbo needs exhaust gas and time, a compressor hangs on the crankshaft.
local function charge(car, parts, p, gas, dt)
    if parts.boost == 0 then return 0 end
    local turns = min(1, max(0, (car.rpm - p.idle) / (0.45 * (p.redline - p.idle))))
    local target = gas ~= 0 and turns or 0
    if parts.lag == 0 then car.boost = target
    else car.boost = target + (car.boost - target) * exp(-dt / (target > car.boost and parts.lag or 0.18)) end
    return parts.boost * car.boost
end

-- The bottle empties while the driver holds the button and the engine pulls.
local function nitro(car, parts, open, u, dt)
    if parts.charge == 0 then
        car.nitro, car.burning = 0, false
        return 0
    end
    car.burning = open and u > 3 and car.nitro > 0
    car.nitro = max(0, min(1, car.nitro + (car.burning and -dt / parts.charge or dt / refill)))
    return car.burning and parts.watts * Feel.thrust / max(14, u) or 0
end

-- Nothing pulls beyond the limiter, and a run down a hill does not get past it either. A tuned limiter replaces the one
-- of the game.
local function govern(car, setup, u, drive, brake)
    local ceiling = u < 0 and Feel.reverse or min(setup.limit, (car.unleashed or setup.parts.pace > 0) and Feel.wire or Feel.governor)
    local left = ceiling - abs(u)
    if left > 1 then return drive, brake end
    return drive * max(0, left), brake + max(0, -left) * 4 * setup.mass
end

-- What the pedals ask of the tyres in newtons. A pedal against the direction of travel brakes.
function Drivetrain.demand(car, setup, input, u, road, dt)
    local p, parts = Power.spec(car), setup.parts
    local rolling = abs(u) > 0.4
    local opposite = rolling and u * input.gas < 0
    local dead = Power.silent(car) or car.damage >= 1
    local gas = (input.brake or opposite or dead) and 0 or input.gas
    local speed = rolling and u or 0
    local push, drag, rpm = Power.engine(car, p, car.spec.radius, speed, car.spin, gas, dt, road, setup.mass,
                                         1 + parts.final, 1 + parts.shift)
    local turns = p.redline > p.idle and (rpm - p.idle) / (p.redline - p.idle) or 0
    car.rpm = dead and 0 or rpm
    push = push * (1 + parts.torque + parts.top * turns + charge(car, parts, p, gas, dt)) * setup.thrust
    if gas > 0 and car.gear > 0 then push = push + nitro(car, parts, input.nitro, u, dt)
    else nitro(car, parts, false, u, dt) end
    local pedal = input.brake and 1 or opposite and min(1, abs(input.gas)) or 0
    local brake = setup.brake * max(pedal, car.damage >= 1 and 0.35 or 0)
    push, brake = govern(car, setup, u, push, brake)
    return {drive = gas < 0 and -push or push, brake = brake, drag = drag * setup.mass, hand = input.hand, engine = p}
end

function Drivetrain.consume(car, demand, distance, setup, dt)
    if car.off then return end
    local p = demand.engine
    car.energy = Power.consume(p, car.energy, car.rpm, dt, abs(distance), abs(demand.drive) / p.mass, demand.brake / p.mass)
end

-- Standing still, a running engine only keeps itself going.
function Drivetrain.idle(car, setup, dt)
    local p = Power.spec(car)
    car.gear, car.shift, car.boost, car.rpm = 0, nil, 0, (Power.silent(car) or car.damage >= 1) and 0 or p.idle
    nitro(car, setup.parts, false, 0, dt)
    if not car.off then car.energy = Power.consume(p, car.energy, car.rpm, dt, 0, 0, 0) end
end

return Drivetrain
