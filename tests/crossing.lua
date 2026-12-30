local Activities = require("games.linden.activities")
local Crossing = require("games.linden.character.animation.crossing")
local base = {id = 1, x = 0, z = 0, yaw = 0, speed = 0}
local open, wall = {blocked = function() return false end}, {blocked = function() return true end}

-- The settled share of the crossed pose.
local function share(short, state, world)
    state.sitting = state.sitting ~= false
    return Crossing.new(short):update(setmetatable({state = state}, {__index = base}), world, 1, 1, 1)
end

-- Only the length of the skirt decides on its own. A choice overrides it, a lack of room overrides everything.
local function rules()
    assert(share(true, {}) == 1 and share(false, {}) == 0)
    assert(share(true, {legPose = 2}) == 0 and share(false, {legPose = 3}) == 1)
    assert(share(true, {}, open) == 1 and share(true, {legPose = 3}, wall) == 0)
    for _, state in ipairs({{car = 1}, {activity = 5}, {sitting = false}}) do
        state.legPose = 3
        assert(share(true, state) == 0)
    end
end

-- The leg rises after sitting down, without a jump, and comes down again on request.
local function transition()
    local crossing, player, last = Crossing.new(true), setmetatable({state = {sitting = true}}, {__index = base}), 0
    assert(crossing:update(player, open, 1, 0.9, 0.02) == 0)
    for _ = 1, 40 do
        local now = crossing:update(player, open, 1, 1, 0.02)
        assert(now >= last and now - last < 0.06)
        last = now
    end
    assert(last == 1)
    player.state.legPose = 2
    for _ = 1, 20 do last = crossing:update(player, open, 1, 1, 0.02) end
    assert(last == 0)
end

local function choices()
    local player = {state = {wave = 0}, speed = 0}
    assert(Activities.play(player, "seat:3") and player.state.legPose == 3)
    assert(Activities.play(player, "seat:1") and player.state.legPose == nil)
    assert(not Activities.play(player, "seat:4") and not Activities.play(player, "seat:0"))
end

rules()
transition()
choices()
