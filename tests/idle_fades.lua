local Figure = require("tests.animation_figure")
local Game = require("games.linden.client")
local moment = require("tests.idle_moment")
local flat = {height = function() return 0 end, solids = function() return false end}
local joints = {"head", "pelvis", "upperarm_l", "lowerarm_l", "hand_l", "middle_03_l", "upperarm_r", "lowerarm_r", "hand_r",
                "middle_03_r", "calf_l", "foot_l", "calf_r", "foot_r"}

local function spots(figure)
    local list = {}
    for i, joint in ipairs(joints) do list[i] = {figure:at(joint)} end
    return list
end

-- Largest way of a joint between two frames.
local function pace(figure, seconds)
    local before, worst = spots(figure), 0
    for _ = 1, seconds * 60 do
        local now = spots(figure:run(1 / 60))
        for i = 1, #now do
            worst = math.max(worst, math.sqrt((now[i][1] - before[i][1])^2 + (now[i][2] - before[i][2])^2 + (now[i][3] - before[i][3])^2))
        end
        before = now
    end
    return worst
end

local reasons = {
    walking = function(player) player.speed = 1.65 end,
    running = function(player) player.speed = 5.8 end,
    turning = function(player) player.turn = 1.5 end,
    phone = function(player) player.state.device = 1 end,
    tablet = function(player) player.state.device = 2 end,
    call = function(player) player.state.device = 3 end,
    load = function(player) player.state.carry = 1 end,
    emote = function(player) player.state.wave, player.state.emote = 2, 1 end,
    seat = function(player) player.state.sitting = true end,
    work = function(player) player.state.remaining = 3 end,
    jump = function(player) player.state.lift = 0.2 end,
    style = function(player) player.state.walk = 5 end,
}

-- Begin something after standing for some seconds.
local function begin(body, walk, id, time, reason, seconds)
    local figure = Figure.new(body, {walk = walk}, flat)
    figure.player.id, figure.time = id, time - seconds
    figure:run(seconds)
    local weight = figure.motion.idle.weight
    reason(figure.player)
    return pace(figure, 0.4), weight, figure.motion.idle.weight
end

-- Whatever starts, the wait lets go within 0.4 seconds. No joint jumps or moves much faster than without a wait.
local function interrupted(body, walk, act)
    for name, reason in pairs(reasons) do
        local id, time = moment(walk, act)
        local fastest, before, after = begin(body, walk, id, time, reason, 5)
        local plain, none = begin(body, walk, id, time, reason, 0.5)
        assert(before == 1 and none == 0, "Nobody waits")
        assert(fastest < math.max(0.16, 1.1 * plain), ("A joint jumped by %.3f m from %s to %s"):format(fastest, act, name))
        assert(name == "style" or after == 0, "The wait goes on during " .. name)
    end
end

-- A turn of the figure itself counts without a value from the actor. A slow one does not.
local function turning(body)
    local figure = Figure.new(body, {walk = 1}, flat):run(4)
    for _ = 1, 30 do
        figure.player.yaw = figure.player.yaw + 1.2 / 60
        figure:run(1 / 60)
    end
    assert(figure.motion.idle.weight == 0, "The wait ignores a turn")
    figure.player.turn = 0.1
    assert(figure:run(4).motion.idle.weight == 1, "A slow turn suppressed the wait")
end

-- Editors show the neutral posture, and a teleport starts anew.
local function neutral(body)
    assert(Figure.new(body, {walk = 2}):run(5).motion.idle.weight == 0, "An editor preview fidgets")
    local figure = Figure.new(body, {walk = 2}, flat):run(5)
    figure:apply(3)
    assert(figure.motion.idle.weight == 0 and figure.motion.sway == 0, "A pause kept the old weight")
end

-- The camera stays above the feet while the hips move.
local function camera(body)
    local figure = Figure.new(body, {walk = 6}, flat):run(4)
    local view, low, high = {first = true, yaw = 0, pitch = 0}, 9, -9
    for _ = 1, 40 do
        figure:run(1)
        local base = Game.viewpoint(view, figure.player, figure)
        assert(math.abs(base.x) < 1e-9 and math.abs(base.z) < 1e-9, "The camera sways")
        low, high = math.min(low, figure.motion.x), math.max(high, figure.motion.x)
    end
    assert(high - low > 0.03, "The hips stand still")
end

for body = 1, 2 do
    for _, case in ipairs({{1, "clasp"}, {2, "neck"}, {3, "akimbo"}, {4, "forearm"}, {6, "shoulders"}}) do
        interrupted(body, case[1], case[2])
    end
    turning(body)
    neutral(body)
    camera(body)
end
