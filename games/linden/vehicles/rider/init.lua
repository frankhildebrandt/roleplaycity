local Chassis = require("games.linden.vehicles.chassis")
local Rotation = require("games.linden.character.animation.rotation")
local feet = require("games.linden.vehicles.rider.feet")
local grip = require("games.linden.vehicles.rider.grip")
local sin, cos = math.sin, math.cos

local lean = {Fahrrad = 0.59, ["E-Scooter"] = 0.10, Motorroller = 0.25, Motorrad = 0.62}

-- The saddle is 1 cm below the standard chair. On the scooter, undo the chair drop and soften the knees.
local function posture(motion, spec, steer, roll)
    local pose, t = motion.pose, motion.seated
    local standing = spec.category == "E-Scooter"
    local lift = standing and motion.drop*motion.scale - 0.046 or -0.01
    local offset = motion.offset + t*(spec.seatY + lift)
    local reach = 1.63 - motion.height
    local bench = spec.category == "Motorroller" or spec.category == "Motorrad"
    local seat = spec.seatZ - (bench and math.max(0, reach)*0.40 or 0)
    local bend = t*(lean[spec.category] + (standing and 0 or reach*0.58) + (bench and 0.75 or 0.50)*steer^2)
    local twist, bank = 0.75*steer*t, (bench and 0.55 or 0.42)*steer*t
    motion.gait:turn(-0.4*bend, 0, 0)
    pose:rotate("spine_01", -0.6*bend, 0, bank)
    pose:rotate("spine_02", 0, 0, 0)
    pose:rotate("spine_03", 0, -twist, 0)
    pose:turn("neck_01", 0.38*bend, 0.25*twist, -0.5*bank)
    pose:turn("head", 0.48*bend, 0.32*twist, -0.5*bank - 0.38*roll)
    local chest = Rotation.euler({}, -bend, 0, bank)
    Rotation.multiply(chest, chest, Rotation.euler({}, 0, -twist, 0))
    return offset, seat, Rotation.inverse(chest, chest)
end

-- Follow the eyes in first person, including the head's small counter-rotation in a bend.
local function eyes(motion)
    local pose, k = motion.pose, motion.scale/2
    local ax, ay, az = pose:point("eye_l", pose:pivot("eye_l"))
    local bx, by, bz = pose:point("eye_r", pose:pivot("eye_r"))
    local c, s = cos(motion.yaw), sin(motion.yaw)
    motion.eyeX = motion.x + ((ax+bx)*c + (az+bz)*s)*k
    motion.eyeZ = motion.z + ((az+bz)*c - (ax+bx)*s)*k
    motion.eyeY = motion.offset + (ay+by)*k
end

-- Pitch and roll the entire solved pose around its pelvis, then let Avatar apply yaw.
local function mount(motion, car, pitch, roll, offset, seat)
    local pose, k, t = motion.pose, motion.scale, motion.seated
    local _, py, pz = pose:pivot("pelvis")
    local x, y, z = Chassis.mount(car, pitch, roll, 0, offset + py*k, seat + pz*k)
    x, z = x - sin(car.yaw)*pz*k, z - cos(car.yaw)*pz*k
    if t < 1 then
        local from = motion.standing
        motion.x, motion.z = from.x + (x-from.x)*t, from.z + (z-from.z)*t
        motion.ground = car.y + ((motion.ground or car.y)-car.y)*(1-t)
    else
        motion.x, motion.z, motion.yaw, motion.ground = x, z, car.yaw, car.y
    end
    motion.offset = y - car.y - py*k
    pose:turn("pelvis", pitch, 0, roll)
end

return function(fleet, car, motion, spec, pitch, roll)
    pitch, roll = pitch*motion.seated, roll*motion.seated
    local offset, seat, inverse = posture(motion, spec, car.steer, roll)
    feet(motion, spec, car.crank, offset, seat)
    grip(motion, spec, car.steer, offset, seat, inverse)
    mount(motion, car, pitch, roll, offset, seat)
    eyes(motion)
end
