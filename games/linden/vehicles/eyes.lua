local cos, sin = math.cos, math.sin

-- Follow the eyes in first person, including the head's small counter-rotation in a bend.
return function(motion)
    local pose, k = motion.pose, motion.scale/2
    local ax, ay, az = pose:point("eye_l", pose:pivot("eye_l"))
    local bx, by, bz = pose:point("eye_r", pose:pivot("eye_r"))
    local c, s = cos(motion.yaw), sin(motion.yaw)
    motion.eyeX = motion.x + ((ax+bx)*c + (az+bz)*s)*k
    motion.eyeZ = motion.z + ((az+bz)*c - (ax+bx)*s)*k
    motion.eyeY = motion.offset + (ay+by)*k
end
