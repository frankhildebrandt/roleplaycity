local Interactions = require("games.linden.character.interactions")

-- A remote actor may first appear midway through a transfer, before its first base pose.
local function join(id, left, carry)
    local state, motion = {activity = id, remaining = left, carry = carry}, {}
    local player = {state = state, speed = 0}
    local animator = Interactions.new({}, {})
    animator:prepare(player, 8, motion)
    assert(motion.carry > 0.4 and motion.carry < 0.6, "Missed the first carry weight")
    state.activity = nil
    animator:prepare(player, 8.02, motion)
    assert(motion.carry == nil)
end
join(3, 0.35, 29)
join(4, 1.10, nil)

-- Include root retreat, stature and heading in each foot and hand measurement.
local function world(pose, motion, bone, x, y, z)
    if not x then x, y, z = pose:pivot(bone) end
    x, y, z = pose:point(bone, x, y, z)
    local c, s = math.cos(motion.yaw), math.sin(motion.yaw)
    return motion.x + (x*c + z*s) * motion.scale, motion.offset + y * motion.scale,
           motion.z + (z*c - x*s) * motion.scale
end

local function sole(pose, motion, bone, back)
    local x, _, z = pose:pivot(bone)
    local u, _, v = world(pose, motion, bone, x, 0, z + back)
    return function()
        local a, b, c = world(pose, motion, bone, x, 0, z + back)
        assert(math.abs(b) < 0.004 and (a-u)^2 + (c-v)^2 < 0.003^2, "Sole slipped during transfer")
    end
end

-- Follow the entire action, including the immediate server-side change of ownership.
return function(id, player, pose, motion, frame)
    local pickup, state = id == 3, player.state
    player.x, player.z, player.yaw = 4, 7, 0.75
    state.activity, state.carry = nil, not pickup and 29 or nil
    frame(-1 / 60)
    local checks = {}
    for _, side in ipairs({"l", "r"}) do
        checks[#checks + 1] = sole(pose, motion, "foot_" .. side, 0.052)
        checks[#checks + 1] = sole(pose, motion, "ball_" .. side, 0)
    end
    local start = motion.eyeY
    local x, y, z = world(pose, motion, "hand_r")
    local carried = pickup and 29 or nil
    state.activity, state.carry = id, carried
    local duration = Interactions.duration[id]
    for i = 0, duration * 60 do
        frame(i / 60)
        for _, check in ipairs(checks) do check() end
        assert(player.x == 4 and player.z == 7 and player.yaw == 0.75 and state.carry == carried)
        local a, b, c = world(pose, motion, "hand_r")
        assert((a-x)^2 + (b-y)^2 + (c-z)^2 < 0.075^2, "Wrist snapped during transfer")
        x, y, z = a, b, c
        if i == 0 then assert(motion.carry == (pickup and 0 or 1)) end
        if i == 47 then
            assert(motion.eyeY < start - 0.45 and motion.offset < -0.26, "Missing crouch")
            for _, side in ipairs({"l", "r"}) do
                local u, v, w = world(pose, motion, "middle_01_" .. side)
                local front = (player.x-u)*math.sin(player.yaw) + (player.z-w)*math.cos(player.yaw)
                assert(v > 0.29 and v < 0.59 and front > 0.38, "Hand missed the load")
            end
        end
        if i == 88 then assert(motion.carry == (pickup and 1 or 0)) end
    end
    assert(motion.carry == nil and math.abs(motion.eyeY - start) < 0.015)
    frame(0.40)
    assert(motion.carry)
    state.activity = nil
    frame(0.42)
    assert(motion.carry == nil, "Cancelled action retained the carry override")
end
