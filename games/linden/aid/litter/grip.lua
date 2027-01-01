-- Both hands of the one who pushes lie on the bar. While the stretcher is still in the car it hangs higher, and on the way
-- back in it leaves the hands behind.
local Numbers = require("games.linden.aid.litter.numbers")
local bar = require("games.linden.aid.litter.mesh").handle
local grab = require("games.linden.character.animation.grab")
local min, max, sin, cos = math.min, math.max, math.sin, math.cos
local close = {1.10, 1.18, 1.26, 1.33, -0.035, -0.1, 0.26, -0.38, 0.95}
local palm, fingers, elbow = {0, -0.94, 0.34}, {0.10, -0.30, 0.95}, {0.55, -1, -0.5}

return function(motion, player, world)
    local litter = world and world.litters and world.litters.list[Numbers.pushing(player.state)]
    if not litter or not litter.known then return end
    local x, z = litter.x + sin(litter.yaw)*bar.z - motion.x, litter.z + cos(litter.yaw)*bar.z - motion.z
    local front = -x*sin(motion.yaw) - z*cos(motion.yaw)
    local weight = motion.act.load * max(0, min(1, (0.75 - front) / 0.15))
    if weight <= 0 then return end
    local lean = 0.07 + 0.05 * min(1, player.speed / 2)
    local pose, height = motion.pose, litter.y + bar.y - motion.ground
    pose:rotate("spine_01", -lean, 0, 0)
    pose:rotate("spine_02", 0, 0, 0)
    pose:rotate("spine_03", 0, 0, 0)
    for sign = -1, 1, 2 do
        grab(motion, sign < 0 and "l" or "r", sign, {
            x = 0.185, y = max(0.8, min(1.6, height)) + 0.03, front = max(0.25, front), along = 0.52, forward = 0.16,
            fingers = fingers, palm = palm, elbow = elbow, shape = close, grip = weight,
        }, lean, weight)
    end
end
