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

-- Hold both heel and toe in place through the entire squat, including on an incline.
local function sole(f, bone, height, back)
    local x, y, z = f:at(bone, height, back)
    local floor = f.terrain and f.terrain:height(x, z) or 0
    assert(math.abs(y - floor) < 0.004, "Sole missed the ground")
    return function()
        local a, b, c = f:at(bone, height, back)
        assert((a-x)^2 + (b-y)^2 + (c-z)^2 < 0.003^2, "Sole slipped during transfer")
    end
end

-- Follow the entire action, including the immediate server-side change of ownership.
local function transfer(id, f)
    local player, motion = f.player, f.motion
    local pickup, state = id == 3, player.state
    player.x, player.z, player.yaw = 4, 7, 0.75
    state.activity, state.carry = nil, not pickup and 29 or nil
    f.time = -1 / 60
    f:frame(f.time)
    local checks = {}
    for i, side in ipairs({"l", "r"}) do
        local foot = motion.gait.feet[i]
        checks[#checks + 1] = sole(f, "foot_" .. side, foot.heelY, foot.heelZ)
        checks[#checks + 1] = sole(f, "ball_" .. side, -foot.sole.thickness, 0)
    end
    local start = motion.eyeY
    local x, y, z = f:at("hand_r")
    local carried = pickup and 29 or nil
    state.activity, state.carry = id, carried
    local last, first = Interactions.duration[id] * 60, pickup and 38 or 44
    local u, v, w, gap
    for i = 0, last do
        f:frame(i / 60)
        for _, check in ipairs(checks) do check() end
        assert(player.x == 4 and player.z == 7 and player.yaw == 0.75 and state.carry == carried)
        local a, b, c = f:at("hand_r")
        assert((a-x)^2 + (b-y)^2 + (c-z)^2 < 0.075^2, "Wrist snapped during transfer")
        x, y, z = a, b, c
        local gx, gy, gz, yaw = motion:grasp()
        local front = (player.x-gx)*math.sin(yaw) + (player.z-gz)*math.cos(yaw)
        if i == 0 or i == last then
            local holding = (i == last) == pickup
            assert(holding == (front > 0.30 and gy - f.ground > 0.98), "Incorrect pose at handoff")
        end
        if i == first then
            u, v, w, gap = gx, gy, gz, f:distance("hand_r", "middle_03_r")
            local level = v - f.ground
            assert(level > (f.terrain and 0.36 or 0.38) and level < 0.45, "Grip height changed with stature")
        elseif i == first + 10 then
            assert((gx-u)^2 + (gy-v)^2 + (gz-w)^2 < 0.01^2, "Load moved while changing grip")
            local change = gap - f:distance("hand_r", "middle_03_r")
            assert(change * (pickup and 1 or -1) > 0.02, "Grip changed too early or too late")
        end
        if i == 47 then
            assert(motion.eyeY < start - 0.45 and motion.offset < -0.26, "Missing crouch")
            for _, side in ipairs({"l", "r"}) do
                local u, v, w = f:at("middle_01_" .. side)
                local front = (player.x-u)*math.sin(player.yaw) + (player.z-w)*math.cos(player.yaw)
                assert(v - f.ground > 0.29 and v - f.ground < 0.59 and front > 0.38, "Hand missed the load")
            end
        end
    end
    assert(motion.carry == nil and math.abs(motion.eyeY - start) < 0.015)
    f:frame(1.90, 0.40)
    assert(motion.carry)
    state.activity = nil
    f:frame(1.92, 0.42)
    assert(motion.carry == nil, "Cancelled action retained the carry override")
end

return function(actor, body, height, id)
    transfer(id, actor(body, height, id))
    local slope = actor(body, height, id)
    slope.terrain = {height = function(_, x) return 1.75 + 0.12 * (x - 4) end}
    transfer(id, slope)
end
