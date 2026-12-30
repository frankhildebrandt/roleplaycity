local abs, min, max = math.abs, math.min, math.max
local Gearbox = {}

-- Use the wheel speed after the step for the instruments, including reverse.
function Gearbox.rpm(p, gear, speed, shaft)
    return min(p.redline, max(p.idle, abs(speed) * shaft * p.ratios[gear]))
end

-- With the pedal down, always take the gear that pushes hardest. The speed lost or gained during the shift counts on the
-- way up. The way down needs a clear gain and room before the redline, or the gearbox would hunt on a steep climb.
local function sport(p, gear, shaftRpm, drift)
    local function push(choice, rpm)
        return p.torque(rpm * p.ratios[choice]) * p.ratios[choice]
    end
    if gear < p.gears then
        local after = shaftRpm + drift * p.shiftTime
        if after * p.ratios[gear+1] > p.down and push(gear+1, after) >= push(gear, max(after, shaftRpm)) then
            return gear + 1
        end
    end
    if gear > 1 and shaftRpm * p.ratios[gear-1] < 0.80 * p.redline
        and push(gear-1, shaftRpm) > 1.12 * push(gear, shaftRpm) then return gear - 1 end
    return gear
end

-- On climbs, check that the next gear can sustain the road load before shifting.
local function automatic(p, gear, shaftRpm, throttle, load, drift)
    if p.gears == 1 then return 1 end
    local up = p.up * (0.72 + 0.28 * throttle)
    if not gear or gear < 1 then
        gear = 1
        while gear < p.gears and shaftRpm * p.ratios[gear] >= up do gear = gear + 1 end
        return gear
    end
    local rpm = shaftRpm * p.ratios[gear]
    if gear > 1 and rpm < p.down then return gear - 1 end
    if gear < p.gears and rpm >= p.redline then return gear + 1 end
    if throttle >= 0.95 then return sport(p, gear, shaftRpm, drift) end
    if gear < p.gears and rpm >= up and throttle > 0 then
        local ratio = p.ratios[gear+1]
        local after = (shaftRpm + drift * p.shiftTime) * ratio
        if after > p.down and p.torque(after) * ratio * throttle >= load then return gear + 1 end
    end
    return gear
end

-- Return the fraction of this step for which torque reaches the wheels. The road load is in newtons, positive ahead,
-- the scale in newtons at the tyre for each Nm at the gearbox output, the mass in kg. Pause stretches the shift time.
function Gearbox.select(car, p, speed, shaft, gas, dt, road, scale, mass, pause)
    local previous, delay = car.gear, car.shift or 0
    if speed == 0 then
        if gas == 0 then
            car.gear, car.shift = 0, nil
            return 0
        end
        if previous ~= 0 then delay = 0 end
        car.gear = delay >= dt and 0 or (gas < 0 and -1 or 1)
    elseif speed < 0 then
        car.gear, delay = -1, 0
    elseif delay == 0 then
        car.gear = automatic(p, previous, speed * shaft, gas, -road / scale, road / mass * shaft)
        if previous and previous > 0 and car.gear ~= previous then delay = p.shiftTime * (pause or 1) end
    end
    car.shift = delay > dt and delay - dt or nil
    return max(0, 1 - delay / dt)
end

return Gearbox
