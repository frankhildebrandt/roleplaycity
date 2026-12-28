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

-- A fuller abdomen pushes the two low gestures forwards and upwards. Carry the shoulder along
-- so the elbow can still bend. This IK runs when the outfit is fitted, never during a frame.
local function front(arm, pair, act, base, depth)
    local a, b = unpack(pair)
    local clasp = act == Acts.clasp
    local reach = depth / 0.177
    local elbow = {a.elbow[1] + reach * 0.55, a.elbow[2], a.elbow[3] + 0.48 * reach}
    local x = a[2] + (b[2] - a[2]) * base + (clasp and 0 or 0.025 * reach)
    local y = a[3] + (clasp and 0.159 or 0.042) * reach
    local z = a[4] + (b[4] - a[4]) * base + depth + reach * 0.021
    return arm:reach({a[1], x, y, z, along = a.along, fingers = a.fingers, palm = a.palm, elbow = elbow,
                      forward = 0.45 * reach})
end

function Reach.fit(pose, body, waist, depth, base)
    local set, fitted = keys(pose, body), {}
    local share = (waist / set.scale - narrow) / (wide - narrow)
    local extra = (depth or 0) / set.scale
    local arm = extra > 0 and Arm.new(pose)
    for _, act in pairs(Acts) do
        if arm and (act == Acts.forearm or act == Acts.clasp) then
            local t = ((base or waist) / set.scale - narrow) / (wide - narrow)
            local right = front(arm, act.arm, act, t, extra)
            fitted[act] = {l = act.left and front(arm, act.left, act, t, extra) or right, r = right}
        elseif act.arm then
            fitted[act] = {l = between(set[act].l, share), r = between(set[act].r, share)}
        end
    end
    return fitted
end

return Reach
