local Figure = require("tests.animation_figure")
local Styles = require("games.linden.character.animation.idle.styles")
local abs, max, min = math.abs, math.max, math.min
local flat = {height = function() return 0 end}
local joints = {"pelvis", "head", "hand_l", "hand_r", "calf_l", "calf_r", "spine_03"}

local function waiting(body, walk, id, start)
    local figure = Figure.new(body, {walk = walk}, flat)
    figure.player.id, figure.time = id, start or 100
    return figure
end

local function spots(figure)
    local list = {}
    for i, joint in ipairs(joints) do list[i] = {figure:at(joint)} end
    return list
end

local function apart(a, b)
    local worst = 0
    for i = 1, #a do
        for axis = 1, 3 do worst = max(worst, abs(a[i][axis] - b[i][axis])) end
    end
    return worst
end

-- Follow a figure for a while and sum up how it waits.
local function habits(body, walk)
    local figure = waiting(body, walk, 9):run(4)
    local idle, gait = figure.motion.idle, figure.motion.gait
    local seen, low, high, chest = {turns = 0, glance = 0, heel = 0, hands = 0}, 9, -9, {9, -9}
    local side, yaw = 0, 0
    for _ = 1, 120 * 10 do
        figure:run(0.1, 20)
        low, high = min(low, gait.sway), max(high, gait.sway)
        if abs(idle.side) > 0.3 and idle.side * side <= 0 then seen.turns, side = seen.turns + 1, idle.side end
        seen.glance, yaw = seen.glance + abs(figure.motion.face.yaw - yaw), figure.motion.face.yaw
        for _, foot in ipairs(gait.feet) do seen.heel = max(seen.heel, -foot.pitch) end
        if idle.act.arm and idle.hold > 0.5 then seen.hands = seen.hands + 0.1 end
        chest = {min(chest[1], figure.motion.frame.breath), max(chest[2], figure.motion.frame.breath)}
    end
    seen.sway, seen.breath = high - low, chest[2] - chest[1]
    return seen
end

-- The six ways to wait differ in what an onlooker notices.
local function characters(body)
    local all = {}
    for walk = 1, #Styles do all[walk] = habits(body, walk) end
    local natural, casual, brisk, elegant, bouncy, heavy = unpack(all)
    assert(brisk.sway < 0.6 * natural.sway and heavy.sway > 1.3 * natural.sway, "The hips tell no style apart")
    assert(bouncy.turns > 1.6 * natural.turns and casual.turns < natural.turns, "Everyone changes legs alike")
    assert(brisk.glance > 1.3 * casual.glance and bouncy.glance > 1.3 * heavy.glance, "Everyone looks around alike")
    assert(elegant.heel > 0.25 and heavy.heel < 0.05, "The free heel tells no style apart")
    assert(heavy.breath > 1.6 * natural.breath, "Everyone breathes alike")
    for _, seen in ipairs({natural, casual, brisk, elegant}) do
        assert(seen.hands > 2 and seen.hands < 60, "Hands should act now and then")
    end
end

-- Neighbours with the same style neither move together nor repeat themselves.
local function individuals(body)
    local a, b = waiting(body, 1, 21):run(4), waiting(body, 1, 22):run(4)
    local together, again, past = 0, 0, {}
    for beat = 1, 240 do
        local one, two = a:run(0.5, 20).motion.idle.side, b:run(0.5, 20).motion.idle.side
        together, past[beat] = together + one * two / 240, one
    end
    assert(abs(together) < 0.35, "Neighbours sway in step")
    for shift = 10, 120 do
        local alike = 0
        for beat = 1, 120 do alike = alike + abs(past[beat] - past[beat + shift]) / 120 end
        again = max(again, 1 - alike)
    end
    assert(again < 0.95, "The wait repeats itself")
end

-- Neither the frame rate nor the moment of arrival changes how an actor waits.
local function repeatable(body)
    for walk = 1, #Styles do
        local early, late, slow = waiting(body, walk, 7, 90), waiting(body, walk, 7, 104), waiting(body, walk, 7, 90)
        early:run(30)
        late:run(16)
        slow:run(30, 20)
        assert(apart(spots(early), spots(late)) < 0.004, "Arriving later changed the wait")
        assert(apart(spots(early), spots(slow)) < 0.012, "The frame rate changed the wait")
    end
end

for body = 1, 2 do
    characters(body)
    individuals(body)
    repeatable(body)
end
