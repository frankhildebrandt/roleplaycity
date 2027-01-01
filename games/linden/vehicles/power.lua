local Feel = require("games.linden.vehicles.dynamics.feel")
local profiles = require("games.linden.vehicles.power.profiles")
local Gearbox = require("games.linden.vehicles.power.gearbox")
local energy = require("games.linden.vehicles.power.energy")
local abs, min, max = math.abs, math.min, math.max
local Power = {consume = energy}

function Power.spec(car)
    return profiles[car.kind or 1]
end

-- Nothing turns without energy or with the ignition off.
function Power.silent(car)
    return car.energy == 0 or car.off or false
end

-- Rolling resistance on a road as a share of the weight.
function Power.rolling(p)
    return p.kind == "pedal" and 0.006 or 0.012
end

-- The deceleration of a closed throttle in m/s².
local function overrun(p, rpm, engaged)
    if p.kind == "electric" then return 0.95 end
    if p.kind == "pedal" then return 0.12 end
    return engaged * (0.32 + 1.3 * rpm / p.redline)
end

-- Choose the gear and return the push at the driven tyres in newtons, the deceleration of a closed throttle and the
-- shaft speed. Spin is how much faster than the road the driven tyres turn. "final" and "pause" belong to the gearbox.
function Power.engine(car, p, radius, speed, spin, gas, dt, road, mass, final, pause)
    final = p.final * (final or 1)
    local scale, shaft = final * (p.idle > 0 and 0.90 or 0.94) / radius, 30 * final / (math.pi * radius)
    local engaged = Gearbox.select(car, p, speed, shaft, gas, dt, road, scale, mass, pause)
    local rpm = Gearbox.rpm(p, car.gear, abs(speed) + spin, shaft)
    if gas == 0 or car.gear == 0 then return 0, overrun(p, rpm, engaged), rpm, shaft end
    return p.torque(rpm) * p.ratios[car.gear] * scale * engaged * abs(gas), 0, rpm, shaft
end

-- Resolve forces along the current direction of travel. Braking and hill hold
-- can stop the vehicle, but only the driver can select the opposite direction.
local function advance(car, p, model, mass, v, gas, brake, limit, dt, external)
    local opposite = v * gas < 0
    local request = (brake or opposite or Power.silent(car)) and 0 or gas
    local sign = (v < 0 or (v == 0 and gas < 0)) and -1 or 1
    local speed = abs(v)
    local rolling = 9.81 * Power.rolling(p)
    local road = sign * external - rolling
    local condition = 1 - 0.70 * (car.damage or 0)^2
    local grip = sign < 0 and min(model.acceleration, 3.2) or model.acceleration
    local push, retard, rpm, shaft = Power.engine(car, p, model.radius, v, 0, request, dt, road * mass, mass)
    local target = sign < 0 and 1.3 or limit
    local drive = 0
    if request ~= 0 and car.gear ~= 0 then
        target = target * abs(request)
        local available = min((grip + rolling) * condition, push * condition / mass)
        drive = min(available, max(0, (target - speed) / dt - road))
    elseif brake or opposite then
        retard = Feel.brake * (brake and 1 or 0.85) * model.brake
    end
    local free = speed + (road + drive) * dt
    local ceiling = max(target, speed - 0.45 * model.brake * dt)
    local nextSpeed = min(ceiling, max(0, free - retard * dt))
    if speed == 0 and car.gear == 0 then nextSpeed = 0 end
    local distance = (speed + nextSpeed) * dt / 2
    local braking = max(0, (free - nextSpeed) / dt)
    local remaining, fraction = energy(p, car.energy, rpm, dt, distance, drive, braking)
    if not car.off then car.energy = remaining end
    if fraction then nextSpeed = max(0, nextSpeed - drive * (1 - fraction) * dt) end
    if nextSpeed == 0 then
        car.gear, car.shift = 0, opposite and 0.18 or car.shift
    end
    car.rpm = not Power.silent(car) and Gearbox.rpm(p, car.gear, nextSpeed, shaft) or 0
    return sign * nextSpeed
end

-- What a cycle weighs with the person who rides it.
function Power.mass(car)
    return Power.spec(car).mass + (car.load and car.load.mass or 0)
end

-- Move a cycle along its heading. Cars drive in vehicles/dynamics. Grade is rise/run and wind is a signed force in N,
-- positive towards the nose. Leave speed untouched so collision and pose integration can use both endpoints.
function Power.step(car, gas, brake, speedLimit, dt, grade, wind)
    local p = Power.spec(car)
    local model = car.spec
    car.energy = p.kind == "pedal" and 1 or max(0, min(1, car.energy or 1))
    if (car.damage or 0) >= 1 then
        car.gear, car.shift, car.rpm = 0, nil, 0
        return 0
    end
    local speed = car.speed
    if dt <= 0 then return speed end
    local limit = min(model.limit, speedLimit)
    grade = grade or 0
    local mass = Power.mass(car)
    local external = (wind or 0) / mass - 9.81 * grade / math.sqrt(1 + grade*grade)
    local steps = math.ceil(dt * 60)
    for _ = 1, steps do
        speed = advance(car, p, model, mass, speed, gas, brake, limit, dt / steps, external)
    end
    return speed
end

return Power
