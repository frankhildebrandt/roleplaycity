local abs, min, max = math.abs, math.min, math.max
local gravity = 9.81

local function limit(value, extent)
    return max(-extent, min(value, extent))
end

-- Solve the wheel's damper implicitly. The road can push a tyre up but never
-- pull it down. In flight only the strut and the wheel's own weight act on it.
local function support(s, w, ground, dt)
    local strut, mass = s.strut, s.wheelMass
    local y = s.y + w.front*s.nose + w.side*s.bank
    local speed = s.vertical + w.front*s.noseSpeed + w.side*s.bankSpeed
    local travel = w.y-y
    local buffer = 10*max(0, travel-0.78*strut.bump)
    local spring = s.preload + strut.rate*(travel+buffer)
    local free = (mass*(w.speed-gravity*dt) + dt*(strut.damping*speed-spring)) / (mass+dt*strut.damping)
    local bottom = max(w.y+dt*free, y-strut.droop)
    local previous, last = w.speed, w.y
    w.contact = bottom <= ground
    w.y = max(ground, bottom)
    w.speed = speed + limit((w.y-last)/dt-speed, s.spec.cycle and 0.8 or 2)
    if w.contact then
        local force = spring + strut.damping*(w.speed-speed)
        w.load = max(0, force + mass*(gravity+(w.speed-previous)/dt))
        return force
    end
    w.load = 0
    return -mass*(gravity+(w.speed-previous)/dt)
end

-- Project bottomed-out corners onto the rigid body. Limit the tilt first,
-- then raise the body just enough to clear even the highest tyre.
local function stops(s)
    local nose, bank, bottomed = 0, 0, false
    for _, w in ipairs(s.wheels) do
        local over = w.y - s.y - w.front*s.nose - w.side*s.bank - s.strut.bump
        if over > 0 then
            nose, bank, bottomed = nose+w.front*over, bank+w.side*over, true
        end
    end
    nose, bank = s.nose+nose/#s.wheels, s.bank+bank/#s.wheels
    s.nose = limit(nose, 0.50*s.spec.axle)
    s.bank = limit(bank, 0.42*s.spec.track)
    if bottomed or nose ~= s.nose or bank ~= s.bank then
        for _, w in ipairs(s.wheels) do
            s.y = max(s.y, w.y - w.front*s.nose - w.side*s.bank - s.strut.bump)
        end
    end
    for _, w in ipairs(s.wheels) do
        local y = s.y + w.front*s.nose + w.side*s.bank
        if w.y < y-s.strut.droop then
            w.y = y-s.strut.droop
            w.contact, w.load = false, 0
        end
        w.travel = w.y - y
    end
end

-- Nose and bank are the vertical offsets at the front and right springs.
-- Their conjugate forces are pitch and roll torques divided by the lever arm.
local function integrate(s, dt, t, longitudinal, lateral)
    local up, nose, bank = -s.bodyMass*gravity, longitudinal + s.nod, lateral + s.heel
    for _, w in ipairs(s.wheels) do
        local ground = w.start + t*(w.ground-w.start)
        local force = support(s, w, ground, dt)
        up, nose, bank = up+force, nose+w.front*force, bank+w.side*force
    end
    s.vertical = limit(s.vertical+dt*up/s.bodyMass, 5)
    s.noseSpeed = limit(s.noseSpeed+dt*nose/(0.90*s.bodyMass), 2)
    s.bankSpeed = limit(s.bankSpeed+dt*bank/(0.78*s.bodyMass), 2)
    s.y, s.nose, s.bank = s.y+dt*s.vertical, s.nose+dt*s.noseSpeed, s.bank+dt*s.bankSpeed
    stops(s)
end

-- Bound the combined inertial moment before the inside corner unloads completely.
return function(s, dt, acceleration, sideways)
    local forward = acceleration*s.strut.lever/s.spec.axle
    local right = s.spec.cycle and 0 or sideways*s.strut.lever/s.spec.track
    local available = min(s.laden*gravity, #s.wheels*s.strut.rate*s.strut.droop)
    local scale = min(s.laden, 0.90*available/max(0.01, abs(forward)+abs(right)))
    local steps = math.ceil(dt*240)
    for i = 1, steps do integrate(s, dt/steps, i/steps, forward*scale, right*scale) end
    if steps == 0 then stops(s) end
end
