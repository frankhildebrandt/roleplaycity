local Bags = require("games.linden.gear.bags")
local Camera = require("engine.client.camera")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("tests.animation_figure")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Numbers = require("games.linden.aid.litter.numbers")
local Poles = require("games.linden.poles")
local Postures = require("games.linden.postures")
local Slots = require("games.linden.gear.slots")
local State = require("games.linden.state")
local World = require("engine.world")
local controls = require("games.linden.controls")
local max, min, sqrt = math.max, math.min, math.sqrt
local sides = {l = "left", r = "right"}

-- Worn and carried things share one code with a pose, a bed, a device, a weapon, an effect and a dance.
local function code()
    local gear = {back = "pack", hip = "holster", left = "suitcase", right = "coffee"}
    local look = Look.encode(Look.neutral())
    for _, fields in ipairs({{}, {sitting = true}, {sitting = true, pose = 4}, {sitting = true, pose = 4, device = 1},
                             {sitting = true, pose = 12, influence = 2}, {sitting = true, pose = 5, weapon = 1},
                             {bed = Numbers.beds, pose = 34}, {bed = Numbers.beds + 1, influence = 1}, {bed = 3, pose = 40, influence = 1, weapon = 1},
                             {emote = 13, wave = 1.9}, {emote = 29, wave = 0.5, influence = 1},
                             {emote = 40, wave = 1.2, legPose = 3}}) do
        local state = {look = look, mode = 2, wave = 0, gear = gear, holstered = "pistol"}
        for name, value in pairs(fields) do state[name] = value end
        local data = State.encode(state)
        local found = assert(State.decode(data), data)
        for name, value in pairs(fields) do assert(found[name] == value, name .. " got lost in " .. data) end
        for place, id in pairs(gear) do assert(found.gear[place] == id, place .. " got lost in " .. data) end
        assert(found.holstered == "pistol" and State.encode(found) == data)
    end
end

-- On a seat the long weapons go the way of the bags. Folded hands come apart for a cup, not for a bag that is hidden.
local function seat()
    for id, seen in pairs({bat = false, crowbar = false, knife = true, coffee = true, moewenrot = true, suitcase = false}) do
        local state = {sitting = true, gear = {right = id}}
        assert((Slots.held(state, "right") ~= nil) == seen, id .. " on a seat")
        state.sitting = nil
        assert(Slots.held(state, "right") == id, id .. " on foot")
    end
    local sofa = {kind = "seat", has = {deep = true, wide = true, long = true}}
    local support = Postures.support
    Postures.support = function() return sofa end
    for id, pose in pairs({coffee = 11, suitcase = 12, bat = 12}) do
        local player = {x = 0, z = 0, state = {sitting = true, pose = 12, gear = {left = id}}}
        assert(Postures.choose({}, nil, player, false) == pose, id)
    end
    Postures.support = support
end

-- How steep the back of the hand lies, from 0 for level to 1 for upright.
local function slant(f)
    local ax, ay, az = f:at("hand_r")
    local bx, by, bz = f:at("index_01_r")
    local cx, cy, cz = f:at("pinky_01_r")
    local ux, uy, uz, vx, vy, vz = bx - ax, by - ay, bz - az, cx - ax, cy - ay, cz - az
    local x, y, z = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
    return 1 - math.abs(y) / sqrt(x*x + y*y + z*z)
end

-- A pizza box stays level on the hand of somebody who leans back or forwards.
local function level(body)
    local function held(pose)
        return slant(Figure.new(body, {sitting = true, pose = pose, gear = {right = "moewenrot"}}):run(2))
    end
    local plain = held()
    for _, pose in ipairs(Postures.seat) do
        assert(math.abs(held(pose) - plain) < 0.06, "A pizza box tips over in pose " .. pose)
    end
end

-- How deep the middle of the thigh and the calf reach into the suitcase on their side.
local function depth(f, name)
    local hand, sign = f.motion.arms.gear[sides[name]], name == "r" and 1 or -1
    local palm = {f.pose:point("hand_" .. name, f.motion.arms.gear:hand(sign))}
    local deepest = -1
    for _, bone in ipairs({{"thigh_", "calf_"}, {"calf_", "foot_"}}) do
        local a = {f.pose:point(bone[1] .. name, f.pose:pivot(bone[1] .. name))}
        local b = {f.pose:point(bone[2] .. name, f.pose:pivot(bone[2] .. name))}
        for share = 0, 1, 0.1 do
            local x, y, z = a[1] + (b[1] - a[1]) * share, a[2] + (b[2] - a[2]) * share, a[3] + (b[3] - a[3]) * share
            local down = palm[2] - y
            if down > 0.05 and down < 0.38 and math.abs(z - palm[3] - hand.z * down) < 0.28 then
                deepest = max(deepest, sign * (x - palm[1] - hand.x * down) + Bags.suitcase.deep / 2)
            end
        end
    end
    return deepest
end

-- The legs of the widest dances push two suitcases aside.
local function wide(body)
    for _, id in ipairs({13, 15, 20, 29, 31}) do
        local f = Figure.new(body, {emote = id, wave = 2, gear = {left = "suitcase", right = "suitcase"}}):run(1.5)
        for _ = 1, Emotes[id].period * 30 do
            f:step(1 / 30)
            f.motion.arms.gear:follow(f.motion, 1 / 30)
            assert(max(depth(f, "l"), depth(f, "r")) < 0.03, "A leg reaches into a suitcase in dance " .. id)
        end
    end
end

-- Both hands belong to the pole until the dancer stands on the ground again. Then the things are back.
local function pole(body)
    local f = Figure.new(body, {gear = {back = "pack", left = "suitcase", right = "coffee"}}):run(0.5)
    local hold, state = f.motion.arms.gear, f.player.state
    assert(hold.left.shown and hold.right.shown)
    f.player.x, f.player.z = Poles[1].x + 0.5, Poles[1].z
    state.emote, state.wave = 38, 2
    assert(Dance.current(state))
    f:run(0.1)
    for _ = 1, 120 do
        f:step(1 / 60)
        assert(not hold.left.shown and not hold.right.shown, "Something hangs in a hand at the pole")
    end
    state.emote, state.wave = nil, 0
    f:run(3)
    assert(hold.left.shown and hold.right.shown)
end

-- On a seat with a bag in front every key keeps its own task: F lifts, E uses, J opens the gestures, space changes the pose.
local function keys()
    local world, me = World.new(Game.layout), Game.spawn(1, "Nora")
    me.x, me.z, me.yaw, me.state.sitting = 20, 20, 0, true
    local inbox = {ground = {a1 = {id = "sports", x = 20, z = 19, yaw = 0, floor = 0}}}
    local sofa, support = {kind = "seat", has = {front = true, far = true, back = true}}, Postures.support
    local original, focused, down, last = input, window.focused, nil, nil
    Postures.support, window.focused = function() return sofa end, function() return true end
    input = {down = function() return false end, pressed = function(code) return code == down end,
             delta = function() return 0, 0 end, mouse = function() return false end, wheel = function() return 0 end}
    local foot = require("games.linden.gamepad.layouts").foot
    for button, action in pairs({a = "pose:4", b = "app econ lift a1", x = "use", rightshoulder = "gestures"}) do
        down, last = foot[button], nil
        controls(Camera.new(), 1 / 60, function(data) last = data end, me, inbox, {world = world, me = me, inbox = inbox})
        assert(last == action, ("%s does %s instead of %s"):format(button, last, action))
    end
    Postures.support, input, window.focused = support, original, focused
end

code()
seat()
keys()
for body = 1, 2 do
    level(body)
    wide(body)
    pole(body)
end
