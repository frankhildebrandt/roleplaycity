local Chassis = require("games.linden.vehicles.chassis")
local Slide = require("games.linden.vehicles.slide")
local slope = require("games.linden.vehicles.slope")
local shelter = require("games.linden.vehicles.shelter")
local Kinds = require("games.linden.scenery.marks.kinds")
local abs, atan2, max, min, sqrt = math.abs, math.atan2, math.max, math.min, math.sqrt
local locked = 6.4   -- deceleration in m/s² at which tyres leave rubber, the same as in sound/cars.lua

-- A pose correction or clock rewind clears the outer wheels, the cycle's centre contact and the braking sample.
local function follow(track, car, time)
    if track.x then
        local dt = time - track.seen
        local reach = min(6, max(2, 1.8 * abs(car.speed) * dt))
        if dt < 0 or (car.x - track.x)^2 + (car.z - track.z)^2 > reach^2 or abs(car.y - track.y) > 2
            or abs(Chassis.angle(car.yaw - track.yaw)) > 1 then
            track[-1], track[0], track[1], track.brake = nil, nil, nil, nil
            track.speed, track.time = car.speed, time
        end
    end
    track.x, track.y, track.z, track.yaw, track.seen = car.x, car.y, car.z, car.yaw, time
end

-- Speeds arrive in steps. Compare them over a tenth of a second and keep the stronger of lock and lateral slip.
local function slip(track, car, time)
    local dt, speed = time - track.time, abs(car.speed)
    if speed == 0 then
        track.speed, track.time, track.brake = 0, time, 0
        return 0
    end
    if dt >= 0.12 then
        local braking = (abs(track.speed) - speed) / dt
        track.brake = dt < 0.3 and not (car.spec or Chassis).crank and min(1, max(0, braking - locked) / 4) or 0
        track.speed, track.time = speed, time
    end
    return speed > 1 and max(0, track.brake or 0, (Slide.amount(car) - 0.2) / 0.8) or 0
end

-- The outside tyre carries more of the car in a bend. Without simulated springs, estimate it from the arc.
local function pressure(car, wheel, side, yaw, way)
    local ride = car.suspension
    if wheel and wheel.load and ride.laden then
        local load = wheel.load * #ride.wheels / (ride.laden * 9.81)
        return min(1.25, max(0.65, 0.6 + 0.4 * load))
    end
    local turn = car.turn or Chassis.angle(car.yaw - yaw) * abs(car.speed) / way
    return 1 + 0.22 * side * max(-1, min(1, turn * car.speed / 8))
end

-- Water and grit rub off with distance. A skid scuffs a wider patch, then quickly tapers as grip returns.
-- Limit the film's contact area before scaling to avoid clipping only the middle of a loaded tyre's first segment.
local function deposit(mark, patch, load, slide, outside, moisture, snow)
    if not outside then moisture, snow = 0, false end
    if Kinds.pickup(mark, patch, moisture, snow) then
        patch.slide = 0
    else
        local wear = mark.length * load * (1 + 0.5 * slide)
        Kinds.transfer(mark, patch, outside, wear)
        local previous, fade = patch.slide or 0, mark.length / 1.6
        patch.slide = max(slide, previous - fade)
        local rubber = 0.85 * max(slide, previous - 0.5 * fade) * (1 - 2 * moisture)
        if rubber > max(0.05, mark.strength or 0) then
            mark.matter, mark.strength, mark.life = Kinds.matter.rubber, rubber, 75 + 100 * rubber
            mark.falloff = nil
        end
    end
    if mark.matter then
        local contact = mark.falloff and min(1, load) or load
        mark.strength = min(1, mark.strength * contact)
        mark.width = mark.width * (1 + 0.25 * (load - 1) + 0.12 * slide)
    end
end

-- The bicycle runs on a narrow crown despite its large wheel radius.
local function width(spec)
    if spec.crank then return 0.034 end
    return spec.radius * (spec.cycle and 0.32 or 0.6)
end

-- Parked tyres keep their grit. Apply evaporation once and release the old skid when rolling again.
local function resume(patch, time)
    if patch.matter == Kinds.matter.wet then
        patch.amount = patch.amount * math.exp(-(time - patch.stopped) / 10)
    end
    patch.stopped, patch.slide = nil, 0
end

-- Finish the last chord once at the stop. After that, follow the settling suspension without leaving marks.
local function segment(track, side, car, pitch, bank)
    local spec = car.spec or Chassis
    local offset = side * spec.track
    local wheel = Chassis.wheel(car, offset, spec.axle)
    if wheel and wheel.contact == false then
        track[side] = nil
        return
    end
    local x, y, z = Chassis.hub(car, pitch, bank, offset, spec.axle)
    y = y - spec.radius
    local last = track[side]
    local distance2 = last and (x - last.x)^2 + (z - last.z)^2
    if not last or distance2 > 6^2 then
        track[side] = {x = x, y = y, z = z, yaw = car.yaw, stopped = car.speed == 0 and track.seen or nil}
        return
    end
    if car.speed == 0 then
        local parked = last.stopped
        last.stopped = parked or track.seen
        if parked or distance2 < 0.05^2 then
            last.x, last.y, last.z, last.yaw = x, y, z, car.yaw
            return
        end
    else
        if last.stopped then resume(last, track.seen) end
        if distance2 < max(0.5, min(2.5, abs(car.speed) * 0.07))^2 then return end
    end
    local dx, dy, dz = x - last.x, y - last.y, z - last.z
    local way = sqrt(distance2)
    local load = pressure(car, wheel, side, last.yaw, way)
    local mark = {x = (x + last.x) / 2, y = (y + last.y) / 2, z = (z + last.z) / 2, yaw = atan2(-dx, -dz), rise = dy / way,
                  length = way, width = width(spec), shape = Kinds.shape.tyre}
    last.x, last.y, last.z, last.yaw = x, y, z, car.yaw
    return mark, last, load
end

-- Only rear contact patches draw tracks. A cycle has a single patch in the middle.
return function(track, renderer, fleet, car, moisture, snow, time)
    follow(track, car, time)
    local spec, pitch, bank = car.spec or Chassis, slope(fleet, car)
    local slide = slip(track, car, time)
    local sides = spec.cycle and 0 or 1
    for side = -sides, sides, 2 do
        local mark, patch, load = segment(track, side, car, pitch, bank)
        if mark then
            local outside = moisture == 0 and not snow or not shelter(fleet.world, car)
            deposit(mark, patch, load, slide, outside, moisture, snow)
            if mark.matter then renderer:mark(mark) end
        end
    end
end
