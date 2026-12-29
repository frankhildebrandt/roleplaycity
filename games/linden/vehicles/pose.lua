local Chassis = require("games.linden.vehicles.chassis")
local hands = require("games.linden.vehicles.hands")
local eyes = require("games.linden.vehicles.eyes")
local slope = require("games.linden.vehicles.slope")

-- Bend the knees under the dashboard or behind the preceding row. Preserve device and phone grips.
local function passenger(motion, spec, seat)
    local gait, scale, t = motion.gait, motion.scale, motion.seated
    local floor = spec.saloon and 0.028 or spec.floorOffset or 0.205
    local reach = seat.z == spec.seatZ and 0.55 or spec.saloon and 0.357 or 0.402
    for i, foot in ipairs(gait.feet) do
        local ankle, leg = foot.ankle, gait.legs[i]
        local target = leg.hz + leg.depth - (reach + 0.016*foot.sign)/scale
        ankle.x = ankle.x + (leg.hx + leg.span - 0.032*foot.sign - ankle.x)*t
        ankle.knee, ankle.yaw = 0.054*foot.sign*t, 0.018*foot.sign*t
        ankle.y = ankle.y + (foot.height + floor/scale - ankle.y)*t
        ankle.z = ankle.z + (target-ankle.z)*t
    end
    gait:solve()
end

-- Raised heels use a steeper pedal angle to avoid overextending the ankle.
local function pedals(motion)
    local weight = motion.seated
    local pedal = -0.55 + 0.8*motion.gait.arch
    for _, leg in ipairs(motion.gait.legs) do
        motion.pose:turn(leg.thigh, 0.195*weight, 0, 0)
        motion.pose:turn(leg.calf, 0.55*weight, 0, 0)
        motion.pose:turn(leg.foot, pedal*weight, 0, 0)
    end
end

-- Turn the entire rig around its hip joint so the hands stay on the rim on a banked road.
local function mount(motion, car, seat, pitch, roll)
    local pose, k, t = motion.pose, motion.scale, motion.seated
    local _, py, pz = pose:pivot("pelvis")
    local lift = motion.offset + py*k
    local x, y, z = Chassis.mount(car, pitch, roll, seat.x, seat.y + lift, seat.z + pz*k)
    x, z = x - math.sin(car.yaw)*pz*k, z - math.cos(car.yaw)*pz*k
    if t < 1 then
        local a = motion.standing
        motion.x, motion.z = a.x+(x-a.x)*t, a.z+(z-a.z)*t
    else
        motion.x, motion.z, motion.yaw = x, z, car.yaw
    end
    motion.ground = (motion.ground or car.y)*(1-t) + (y-lift)*t
    pose:turn("pelvis", pitch*t, 0, roll*t)
    eyes(motion)
end

return function(fleet, car, motion, index)
    local spec = car.spec or Chassis
    motion.vehicle = car
    local pitch, roll = slope(fleet, car)
    if spec.cycle then return require("games.linden.vehicles.rider")(fleet, car, motion, spec, pitch, roll) end
    local seat = spec.seats[index]
    if index == 1 then pedals(motion) else passenger(motion, spec, seat) end
    hands(motion, index == 1 and car.steer)
    mount(motion, car, seat, pitch, roll)
end
