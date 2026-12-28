local min, max = math.min, math.max
local joulesPerKwh = 3600000
local wheelJoules = {petrol = 8.0e6, diesel = 11.4e6}

-- A nearly empty tank or pack can supply only part of the last drive impulse.
local function consume(stored, used)
    if used > stored then return 0, stored / used end
    return min(1, stored - used)
end

-- Only wheel work supplied by the motor is billable. Drag and rolling resistance
-- never charge the battery, even when the last braking step reaches zero.
return function(p, energy, rpm, dt, distance, drive, braking)
    if p.kind == "pedal" or energy == 0 then return energy end
    local work = p.mass * drive * distance
    if p.kind == "electric" then
        local recovered = min(p.regen * dt, p.mass * min(braking, 2.4) * distance)
        local used = work / 0.87 - 0.70 * recovered
        return consume(energy, used / (joulesPerKwh * p.capacity))
    end
    if drive == 0 and rpm > p.idle * 1.35 then return energy end
    local idle = p.idleFuel * dt / (3600 * p.capacity)
    return consume(max(0, energy - idle), work / (wheelJoules[p.kind] * p.capacity))
end
