local profiles = require("games.linden.vehicles.power.profiles")
local Gearbox = require("games.linden.vehicles.power.gearbox")
local energy = require("games.linden.vehicles.power.energy")
local abs, min, max = math.abs, math.min, math.max
local Power = {}

function Power.spec(car)
    return profiles[car.kind or 1]
end

-- Convert each Nm at the gearbox output to m/s². Grip limits launch thrust.
local function axle(car, p, model, sign, rolling)
    local efficiency = p.idle > 0 and 0.90 or 0.94
    local tuning = 1 + 0.16 * (car.fit and car.fit.motor or 0)
    local condition = 1 - 0.70 * (car.damage or 0)^2
    local scale = p.final * efficiency * tuning * condition / (model.radius * p.mass)
    local grip = model.acceleration * tuning
    if sign < 0 then grip = min(grip, 3.2) end
    return scale, (grip + rolling) * condition
end

local function overrun(p, rpm, engaged)
    if p.kind == "electric" then return 0.95 end
    if p.kind == "pedal" then return 0.12 end
    return engaged * (0.32 + 1.3 * rpm / p.redline)
end

-- Resolve forces along the current direction of travel. Braking and hill hold
-- can stop the vehicle, but only the driver can select the opposite direction.
local function advance(car, p, model, v, gas, brake, limit, dt, external)
    local opposite = v * gas < 0
    local request = (brake or opposite or car.energy == 0) and 0 or gas
    local sign = (v < 0 or (v == 0 and gas < 0)) and -1 or 1
    local speed = abs(v)
    local rolling = 9.81 * (p.kind == "pedal" and 0.006 or 0.012)
    local road = sign * external - rolling
    local scale, grip = axle(car, p, model, sign, rolling)
    local shaft = 30 * p.final / (math.pi * model.radius)
    local engaged = Gearbox.select(car, p, v, shaft, request, dt, road, scale)
    local rpm = Gearbox.rpm(p, car.gear, v, shaft)
    local stop = model.brake * (1 + 0.14 * (car.fit and car.fit.brakes or 0))
    local target = sign < 0 and (model.cycle and 1.3 or 5) or limit
    local drive, retard = 0, 0
    if request ~= 0 and car.gear ~= 0 then
        target = target * abs(request)
        local torque = p.torque(rpm) * p.ratios[car.gear]
        local available = min(grip, torque * scale) * engaged * abs(request)
        drive = min(available, max(0, (target - speed) / dt - road))
    elseif brake or opposite then
        retard = brake and stop or 0.85 * stop
    else
        retard = overrun(p, rpm, engaged)
    end
    local free = speed + (road + drive) * dt
    local ceiling = max(target, speed - 0.45 * stop * dt)
    local nextSpeed = min(ceiling, max(0, free - retard * dt))
    if speed == 0 and car.gear == 0 then nextSpeed = 0 end
    local distance = (speed + nextSpeed) * dt / 2
    local braking = max(0, (free - nextSpeed) / dt)
    local remaining, fraction = energy(p, car.energy, rpm, dt, distance, drive, braking)
    car.energy = remaining
    if fraction then nextSpeed = max(0, nextSpeed - drive * (1 - fraction) * dt) end
    if nextSpeed == 0 then
        car.gear, car.shift = 0, opposite and 0.18 or car.shift
    end
    car.rpm = car.energy > 0 and Gearbox.rpm(p, car.gear, nextSpeed, shaft) or 0
    return sign * nextSpeed
end

-- Grade is rise/run and wind is a signed force in N, positive towards the nose.
-- Leave speed untouched so collision and pose integration can use both endpoints.
function Power.step(car, gas, brake, speedLimit, dt, grade, wind)
    local p = Power.spec(car)
    local model = car.spec or require("games.linden.vehicles.catalog")[car.kind or 1]
    car.energy = p.kind == "pedal" and 1 or max(0, min(1, car.energy or 1))
    if (car.damage or 0) >= 1 then
        car.gear, car.shift, car.rpm = 0, nil, 0
        return 0
    end
    local speed = car.speed
    if dt <= 0 then return speed end
    local limit = min(model.limit, speedLimit)
    grade = grade or 0
    local external = (wind or 0) / p.mass - 9.81 * grade / math.sqrt(1 + grade*grade)
    local steps = math.ceil(dt * 60)
    for _ = 1, steps do
        speed = advance(car, p, model, speed, gas, brake, limit, dt / steps, external)
    end
    return speed
end

return Power
