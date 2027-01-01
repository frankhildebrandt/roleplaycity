local sqrt, asin, acos, sin, cos, pi = math.sqrt, math.asin, math.acos, math.sin, math.cos, math.pi
local min, max = math.min, math.max
local surface = 0.050    -- metres from the middle of the pole to the bones of the palm

-- Find the arm that holds a pole at this place of the rig, whichever way the trunk is turned. A raised arm takes the pole
-- with the palm in front and the thumb on top, a level one from the side. The fingers follow the forearm. "off" takes the hand away from the pole.
return function(motion, sign, x, y, z, off)
    local pose, arm = motion.pose, motion.arms.keys.arm
    local ox, oy, oz = pose:point("spine_03", 0, 0, 0)
    local axes = {}
    for i = 1, 3 do
        local ax, ay, az = pose:point("spine_03", i == 1 and sign or 0, i == 2 and 1 or 0, i == 3 and -1 or 0)
        axes[i] = {ax - ox, ay - oy, az - oz}
    end
    local function turned(a, b, c)
        return {a * axes[1][1] + b * axes[1][2] + c * axes[1][3], a * axes[2][1] + b * axes[2][2] + c * axes[2][3],
                a * axes[3][1] + b * axes[3][2] + c * axes[3][3]}
    end
    local s = arm.shoulder
    local sx, sy, sz = pose:point("spine_03", sign * s[1], s[2], s[3])
    local dx, dy, dz = x - sx, y - sy, z - sz
    local level = max(0.01, sqrt(dx * dx + dz * dz))
    local hx, hz = dx / level, dz / level
    local ix, iz = sign * hz, -sign * hx
    local length = sqrt(level^2 + dy^2)
    local rise = asin(max(-1, min(1, dy / length)))
    local bend = acos(max(-1, min(1, (arm.lower^2 + length^2 - arm.upper^2) / (2 * arm.lower * length))))
    local up = min(1.15, 0.8 * (rise + bend))
    local around = pi / 2 - math.abs(up)
    local px, pz = hx * cos(around) + ix * sin(around), hz * cos(around) + iz * sin(around)
    local fx, fz = hx * sin(around) - ix * cos(around), hz * sin(around) - iz * cos(around)
    local back = (surface + 0.075 * off) / motion.scale
    local at = turned(x - px * back - ox, y - oy, z - pz * back - oz)
    local size, high = 0.53 / (arm.upper + arm.lower), max(0, sin(rise))
    return arm:reach({
        "upperarm_r", (at[1] - s[1]) * size, (at[2] - s[2]) * size, (at[3] + s[3]) * size, along = 0.50,
        fingers = turned(fx * cos(up), sin(up), fz * cos(up)), palm = turned(px, 0, pz),
        elbow = {0.5, -1, -0.3}, raise = 0.24 * high, forward = 0.10 * (1 - high),
    })
end
