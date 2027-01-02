-- Two figures hand something over: both hands meet at the same place, exactly one of them shows the thing, and afterwards
-- nothing is left of the movement.
local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local Meeting = require("games.linden.handover.meeting")
local Slots = require("games.linden.gear.slots")
local Stage = require("tests.handover.stage")
local world = require("engine.world").new({size = 8, extent = 1, generate = function() end})
local cos, sin, sqrt = math.cos, math.sin, math.sqrt

local function person(id, body, height, state)
    local look = Look.neutral()
    look.body, look.height = body, height
    state.look, state.gear = Look.encode(look), state.gear or {}
    local figure = Figure.new(body, state, world, height)
    figure.player.id = id
    return figure
end

local function pair(distance, one, other)
    local a = person(1, one.body or 1, one.height or 5, one.state or {})
    local b = person(2, other.body or 2, other.height or 5, other.state or {})
    Stage.face(a.player, b.player, distance)
    return {a, b, actors = {a.player, b.player}, time = 0}
end

local function step(both, dt)
    both.time = both.time + dt
    for _, figure in ipairs(both) do figure.motion:apply(figure.player, both.time, both.actors, world) end
end

-- Play from half a second before the consent and call "watch" with every moment.
local function play(both, last, good, left, watch)
    for frame = -30, math.floor(last * 60 + 0.5) do
        Stage.show(both.actors[1], both.actors[2], frame / 60, good, left or {})
        step(both, 1 / 60)
        if watch then watch(frame / 60) end
    end
    return both
end

-- How far the held point of the passing hand is from the meeting place, in metres.
local function gap(both, index)
    local figure, other = both[index], both[3 - index]
    local motion, pose = figure.motion, figure.pose
    local pass, hand = motion.arms.handover, motion.arms.gear.keys.hand
    local x, y, z = pose:pivot("hand_r")
    local function at(i, start) return start + hand.knuckles[i] * pass.along + hand.palm[i] * pass.palm end
    x, y, z = pose:point("hand_" .. pass.side.name, pass.side.sign * at(1, x), at(2, y), at(3, z))
    local c, s, k = cos(motion.yaw), sin(motion.yaw), motion.scale
    x, y, z = motion.x + (x * c + z * s) * k, motion.offset + y * k, motion.z + (z * c - x * s) * k
    local first, second = Meeting.height(figure.player.state), Meeting.height(other.player.state)
    local u, v, w = Meeting.place(figure.player, other.player, first, second, world)
    return sqrt((x - u)^2 + (y - v)^2 + (z - w)^2) - pass.grip.short * k
end

-- Short or seated people cannot quite bridge the two metres that the server allows at most.
local function meets(text, distance, one, other, good, left)
    local both = play(pair(distance, one, other), Stage.contact - 0.03, good, left)
    for i = 1, 2 do
        local off = gap(both, i)
        assert(off < (distance < 2 and 0.03 or 0.16),
               ("%s, %.1f m, person %d: %.0f mm off"):format(text, distance, i, off * 1000))
    end
end

for _, distance in ipairs({0.7, 1.1, 1.5, 1.7, 2}) do
    for body = 1, 2 do
        for _, height in ipairs({1, 5, 9}) do
            meets("standing " .. body .. " " .. height, distance, {body = body, height = height}, {body = 3 - body})
        end
        meets("seated " .. body, distance, {body = body, state = {sitting = true}}, {body = body, state = {sitting = true}})
    end
    meets("seated and standing", distance, {state = {sitting = true}}, {})
    meets("small and tall", distance, {body = 2, height = 1}, {body = 1, height = 9})
    meets("left hands", distance, {}, {}, nil, {true, true})
    for _, good in ipairs({"pistol", "pack", "moewenrot", "coffee"}) do
        meets(good, distance, {}, {}, good, {false, true})
    end
end

-- People on one bench look the same way and still find each other.
local bench = pair(0.7, {state = {sitting = true}}, {state = {sitting = true}})
bench.actors[1].yaw, bench.actors[2].yaw = 0, 0
play(bench, Stage.contact - 0.03)
for i = 1, 2 do assert(gap(bench, i) < 0.05, ("bench %d: %.0f mm"):format(i, gap(bench, i) * 1000)) end

-- Without the other person the hand still reaches ahead.
local alone = pair(1.1, {}, {})
alone.actors = {alone[1].player, alone[2].player}
Stage.show(alone.actors[1], alone.actors[2], 0)
for i = 1, 55 do alone[1].motion:apply(alone[1].player, i / 60, {alone[1].player}, world) end
assert(select(3, alone[1]:near("hand_r")) > 0.3)

-- What both show in their hands and on their backs.
local function shown(both, good)
    local count = 0
    for _, player in ipairs(both.actors) do
        for _, side in ipairs({"left", "right"}) do
            if Slots.held(player.state, side) == good then count = count + 1 end
        end
        if Slots.worn(player.state) == good then count = count + 1 end
    end
    return count
end

-- The hands move smoothly there and back, the other hands keep their bags, and the pose ends where it would be anyway.
for _, good in ipairs({"bundle", "pack", "pistol"}) do
    local hands = {right = "suitcase"}
    local giver = {back = good == "pack" and good or nil, left = "food"}
    local both = pair(1.3, {state = {gear = giver}}, {state = {gear = hands}})
    local plain = pair(1.3, {state = {gear = {left = "food"}}}, {state = {gear = hands}})
    local places = {}
    play(both, 2.6, good ~= "bundle" and good or nil, {nil, true}, function(moment)
        if moment >= Stage.contact then both.actors[1].state.gear.back = nil end
        if moment >= 0 and moment < Stage.length then
            assert(shown(both, good) == 1, ("%s shows %d times after %.2f s"):format(good, shown(both, good), moment))
        end
        local first, second = both.actors[1].state, both.actors[2].state
        assert(Slots.held(first, "left") == "food" and Slots.held(second, "right") == "suitcase")
        for i, joint in ipairs({"hand_r", "hand_l"}) do
            local x, y, z = both[i]:near(joint)
            local last = places[i]
            local moved = last and sqrt((x - last[1])^2 + (y - last[2])^2 + (z - last[3])^2) or 0
            assert(moved < 0.06, ("%s: the hand jumps %.0f mm after %.2f s"):format(good, moved * 1000, moment))
            places[i] = {x, y, z}
        end
    end)
    play(plain, 2.6, nil, nil, function() Stage.show(plain.actors[1], plain.actors[2], -1) end)
    for i = 1, 2 do
        assert(both[i].motion.arms.handover.phase == 0)
        for _, joint in ipairs({"hand_l", "hand_r", "head"}) do
            local x, y, z = both[i]:near(joint)
            local u, v, w = plain[i]:near(joint)
            assert(sqrt((x - u)^2 + (y - v)^2 + (z - w)^2) < 0.03, good .. " leaves a trace at " .. joint)
        end
    end
end
