local reach = require("games.linden.character.animation.grasp")
local closed = {
    {0.87, 1.09, 1.03, 0.75, -0.06, 0.32, 0.79, 0.99, 2.3},
    {0.80, 0.99, 0.95, 0.66, 0.01, 0.29, 0.70, 0.80, 1.9},
}

-- A passenger's hands rest on the thighs with the fingers in their natural pose.
return function(motion, arm, inverse, x, y, z, goal, weight, resting)
    local shape = not resting and closed[motion.body] or nil
    reach(motion, arm, inverse, x, y, z, goal, shape, weight)
end
