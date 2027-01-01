-- Lean over somebody hurt: 1 kneels down beside a person on the ground, 2 bends forward to one on a bed or standing.
local Pose = require("games.linden.character.interactions.pose")
local Tend = {seconds = 0.55}
Tend.__index = Tend
local reach = {
    {1.604, -0.098, 0.263, -0.211, 0.179, -0.479, 0.063, 0.075, 0.238},
    {1.456, 0.019, 0.261, -0.087, 0.163, -0.308, -0.002, 0.193, 0.143},
}
local styles = {{drop = 1, lean = 1, arm = 1, gaze = 1}, {drop = 0.12, lean = 0.42, arm = 0.78, gaze = 0.72}}

function Tend.new(pose)
    return setmetatable({pose = pose, amount = 0}, Tend)
end

-- Go down and come up again continuously, also if the work ends early. Newcomers see somebody already at work.
function Tend:advance(state, time)
    local style = styles[state.tend]
    local dt = self.time and time - self.time or math.huge
    self.time = time
    if state.sitting or state.ragdoll or state.bed or state.car then self.amount, self.style = 0, nil return end
    if style and self.amount == 0 then self.style = style end
    self.style = self.style or style
    if style and self.style ~= style then style = nil end
    local step = math.max(0, dt) / Tend.seconds
    self.amount = math.max(0, math.min(1, self.amount + (style and step or -step)))
end

function Tend:apply(player, time, motion)
    self:advance(player.state, time)
    if self.amount == 0 or not self.style then return end
    local pose, style, weight = self.pose, self.style, Pose.ease(self.amount, 0, 1)
    local lean = style.lean * weight
    local drop = (motion.body == 1 and 0.45 or 0.425) + 0.42 * (motion.scale - 1)
    motion:crouch((drop + motion.gait.gain / motion.gait.scale) * style.drop * weight, 0.18 * style.drop * weight)
    pose:turn("spine_01", -0.595 * lean, 0, 0)
    pose:turn("spine_03", -0.242 * lean, 0, 0)
    for sign = -1, 1, 2 do
        local side = sign < 0 and "l" or "r"
        -- The hands work in turns instead of resting.
        local work = 0.07 * math.sin(4.1 * time + sign * 1.1) * weight
        pose:turn("clavicle_" .. side, 0, sign * 0.155 * weight, sign * 0.044 * weight)
        Pose.arm(pose, side, sign, reach[motion.body], style.arm * weight + work, weight - 2 * work, weight)
        Pose.grasp(pose, side, sign, 0.25 * weight + 2 * work, 0.3 * weight)
    end
    Pose.focus(pose, motion.face, weight, (-1.08 + 0.68 * lean) * style.gaze, 0, 0)
    local _, eye = pose:point("eye_l", pose:pivot("eye_l"))
    motion.eyeY = motion.eyeY + (eye * motion.scale + motion.offset - motion.eyeY) * weight
end

return Tend
