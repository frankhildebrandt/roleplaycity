local Acts = require("games.linden.character.animation.idle.acts")
local Arm = require("games.linden.character.animation.arm")
local Rotation = require("games.linden.character.animation.rotation")
local Reach = {}
local narrow, wide = 0.14, 0.24
local cache = {}

-- Solve every goal once per rig, for a slim and for a wide waist.
local function keys(pose, body)
    if cache[body] then return cache[body] end
    local arm = Arm.new(pose)
    local set = {scale = (arm.upper + arm.lower) / 0.53}
    local function solve(goals)
        return goals and {arm:reach(goals[1]), arm:reach(goals[2] or goals[1])}
    end
    for _, act in pairs(Acts) do
        if act.arm then
            local right = solve(act.arm)
            set[act] = {r = right, l = solve(act.left) or right}
        end
    end
    cache[body] = set
    return set
end

local function between(pair, share)
    local pose = {forward = pair[1].forward, raise = pair[1].raise}
    for i = 1, 3 do pose[i] = Rotation.mix({unpack(pair[1][i])}, pair[2][i], share) end
    return pose
end

-- Fit the arms of every act to the width of one waist in metres. Wider and slimmer figures continue the line.
function Reach.fit(pose, body, waist)
    local set, fitted = keys(pose, body), {}
    local share = (waist / set.scale - narrow) / (wide - narrow)
    for _, act in pairs(Acts) do
        if act.arm then fitted[act] = {l = between(set[act].l, share), r = between(set[act].r, share)} end
    end
    return fitted
end

return Reach
