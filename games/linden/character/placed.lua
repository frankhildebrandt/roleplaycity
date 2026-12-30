local cos, sin = math.cos, math.sin

-- Return a function that takes points of a figure's pose to the world. Heights count from the given ground.
return function(motion, ground)
    local c, s, scale = cos(motion.yaw) * motion.scale, sin(motion.yaw) * motion.scale, motion.scale
    return function(x, y, z)
        return motion.x + x*c + z*s, ground + motion.offset + y*scale, motion.z + z*c - x*s
    end
end
