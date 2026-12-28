local Chassis = require("games.linden.vehicles.chassis")
local slope = require("games.linden.vehicles.slope")

-- Fit the arm to the rim in each rig's bind space, mirroring yaw and roll on the right.
local function grip(motion, side, sign, steer)
    local p, short = motion.pose, motion.body == 2
    local h, lift = (motion.scale - 1) * 10, -sign * steer
    local reach = (short and 0.67 - 0.28*h or 0.39 - 0.245*h) + 0.4*lift
    local shoulder = (short and 0.09 or 0.25) + 0.115*h + 0.04*lift
    local inward = 0.45 + (short and -0.028 or 0.028)*h + 0.03*h*h + 0.12*lift + 0.13*lift*lift
    local elbow = short and 0.47 + 0.285*h - 0.015*lift or 0.55 + 0.21*h + 0.03*lift
    local forearm = (short and 0.40 - 0.17*lift or 0.57 - 0.115*lift) + 0.08*h
    p:rotate("upperarm_" .. side, reach, sign*inward, -sign*shoulder)
    p:rotate("lowerarm_" .. side, elbow, sign*forearm, sign*(short and 0.02 or 0.30))
    p:rotate("hand_" .. side, -0.09 - 0.3*lift, sign*0.08, sign*(0.34 + 0.15*h))
end

-- Rotate the solved driver about the same seat as the cabin. The skeleton
-- turns around its pelvis, while the renderer places its root at the feet.
local function seat(motion, car, spec, pitch, roll)
    local x, y, z = motion.pose:pivot("pelvis")
    x, y, z = x*motion.scale, y*motion.scale+motion.offset, z*motion.scale
    local u, h, v = Chassis.mount(car, pitch, roll, spec.seatX+x, spec.seatY+y, spec.seatZ+z)
    local c, s = math.cos(car.yaw), math.sin(car.yaw)
    motion.x, motion.ground, motion.z = u-x*c-z*s, h-y, v+x*s-z*c
    motion.yaw = car.yaw
    motion.pose:turn("pelvis", pitch, 0, roll)
end

-- Keep the seat and hands fixed. Raised heels use a steeper pedal angle to avoid overextending the ankle.
return function(fleet, car, motion)
    local spec = car.spec or Chassis
    motion.vehicle = car
    local pitch, roll = slope(fleet, car)
    if spec.cycle then return require("games.linden.vehicles.rider")(fleet, car, motion, spec, pitch, roll) end
    if motion.seated < 0.95 then return end
    seat(motion, car, spec, pitch, roll)
    local pedal = -0.55 + 0.8*motion.gait.arch
    for _, side in ipairs({"l", "r"}) do
        motion.pose:turn("thigh_" .. side, 0.195, 0, 0)
        motion.pose:turn("calf_" .. side, 0.55, 0, 0)
        motion.pose:turn("foot_" .. side, pedal, 0, 0)
    end
    if motion.hold.tablet < 0.1 then grip(motion, "l", -1, car.steer) end
    if motion.hold.amount < 0.1 then grip(motion, "r", 1, car.steer) end
end
