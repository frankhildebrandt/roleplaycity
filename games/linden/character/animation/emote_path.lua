local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local Path = {}
local min, max = math.min, math.max

-- Solve both ends of the body-size range just once per rig. For fingers that must meet, measure the
-- lateral distance in hand lengths instead of scaling it with the whole arm.
local function key(arm, goal)
    local function reach(out, up, front, spread)
        local elbow = goal.elbow
        if goal.paired then out = out * arm.hand * 0.53 / (arm.upper + arm.lower) end
        return arm:reach({goal[1], out, up, front, fingers = goal.fingers, palm = goal.palm,
            elbow = {spread or elbow[1], elbow[2], elbow[3]}, along = goal.along, raise = goal.raise, forward = goal.forward})
    end
    local result = reach(goal[2], goal[3], goal[4])
    if goal.wide then result.wide = reach(unpack(goal.wide)) end
    return result
end

function Path.solve(arm, goals)
    return {key(arm, goals[1]), key(arm, goals[2]), up = key(arm, goals.up), down = key(arm, goals.down)}
end

local function ease(t, from, to)
    local x = max(0, min(1, (t - from) / (to - from)))
    return x * x * (3 - 2 * x)
end

local function copy(to, from)
    to[1], to[2], to[3], to[4] = from[1], from[2], from[3], from[4]
    return to
end

local first, second = Rotation.new(), Rotation.new()
local goal = {Rotation.new(), Rotation.new(), Rotation.new()}

local function fitted(turn, key, i, depth)
    copy(turn, key[i])
    if key.wide then Rotation.mix(turn, key.wide[i], depth) end
    return turn
end

-- Keep the beat while the hand approaches or leaves. The wrist can trail the sweep of the elbow.
local function target(path, emote, t, depth, sign)
    local a, b = path[1], path[2]
    local beat = emote.beat(t, sign)
    local late = emote.trail and emote.beat(t - emote.trail, sign) or beat
    for i = 1, 3 do
        Rotation.mix(fitted(goal[i], a, i, depth), fitted(second, b, i, depth), i == 3 and late or beat)
    end
    goal.forward = a.forward + (b.forward - a.forward) * beat
    goal.raise = a.raise + (b.raise - a.raise) * beat
    return goal
end

-- A quadratic arc through the guide, eased at both ends. The elbow folds first and the wrist follows it.
local function arc(shown, guide, finish, progress, depth, amount, weight)
    local lead = 0.22 * progress * (1 - progress)
    for i = 1, 3 do
        local t = ease(progress + (i == 2 and lead or i == 3 and -lead or 0), 0, 1)
        local reach = t * t * weight
        if t < 1 then
            local bend = weight * amount * 2 * t * (1 - t)
            Rotation.mix(shown[i], fitted(first, guide, i, depth), bend / (1 - reach))
        end
        Rotation.mix(shown[i], finish[i], reach)
    end
    local t = ease(progress, 0, 1)
    local bend = 2 * t * (1 - t) * amount * weight
    local reach = t * t * weight
    shown.forward = shown.forward + (guide.forward - shown.forward) * bend + (finish.forward - shown.forward) * reach
    shown.raise = shown.raise + (guide.raise - shown.raise) * bend + (finish.raise - shown.raise) * reach
end

-- Grip already takes over each occupied arm. A handset redirects a one-handed sign to the left
-- and rules out gestures which need both hands to meet.
local function available(arm, emote, act)
    if arm.sign == 1 then return emote.side == "left" and 0 or 1 end
    local phone = ease(act.phone, 0, 1)
    if emote.side == "right" then return phone end
    if emote.side == "both" and not emote.solo then return 1 - phone end
    return 1
end

-- Curl the fingers independently of the arm. For a thumbs-up, close the fist before extending the thumb.
local function shape(shown, emote, progress, amount)
    local hand = Hands[emote.shape]
    local fingers = ease(progress, 0.08, emote.curl or 0.93)
    local thumb = emote.thumb and ease(progress, emote.thumb, 1) or fingers
    for i = 1, 9 do
        local weight = (i <= 5 and fingers or thumb) * amount
        shown[i] = shown[i] + (hand[i] - shown[i]) * weight
    end
end

-- Keep the two most recent samples so that an interruption carries the arm's velocity into the return.
function Path.begin(arm, act)
    if act.fresh then
        arm.last, arm.height = arm.path, arm.amount
        arm.start, arm.previous = arm.previous, arm.start
    end
    if act.weight > 0 or act.fade > 0 then
        arm.previous = arm.previous or {Rotation.new(), Rotation.new(), Rotation.new()}
        for i = 1, 3 do copy(arm.previous[i], arm.shown[i]) end
    end
    if act.fresh then arm.shown, arm.past = arm.past, arm.shown end
end

local function follow(arm, coast)
    if coast == 0 then return arm.past end
    for i = 1, 3 do Rotation.mix(copy(goal[i], arm.past[i]), arm.start[i], -coast) end
    goal.forward, goal.raise = arm.past.forward, arm.past.raise
    return goal
end

-- Only the visible part of an interrupted gesture may return. Putting away a tablet must never
-- reveal an old gesture that the hands could not perform while holding the screen.
function Path.apply(keys, arm, act, frame, free)
    local shown, emote = arm.shown, act.emote
    local depth = min(1, (frame.belly or 0) / 0.177)
    shown.free = free
    arm.path, arm.amount = nil, 0
    if free == 0 then return end
    if act.fade > 0 and arm.last then
        local reach = act.reach * min(1, arm.past.free / free)
        arc(shown, arm.last.down, follow(arm, act.coast), act.past, depth, arm.height, reach)
        Hands.mix(shown.shape, arm.past.shape, act.fade * reach)
        arm.path, arm.amount = arm.last, arm.height * act.fade * reach
    end
    if act.shrug ~= 0 then
        local lift = act.shrug * (1 - act.load)
        shown.raise = shown.raise + lift
        Hands.mix(shown.shape, Hands.soft, 8 * math.abs(lift))
    end
    if act.weight == 0 or not emote.arm then return end
    local t = act.time - (arm.sign == -1 and emote.delay or 0)
    local weight = available(arm, emote, act) * (1 - act.load)
    if t <= 0 or weight <= 0 then return end
    local progress = min(act.progress, t / emote.span)
    local path = keys[emote][arm.name]
    local guide = act.lowering and path.down or path.up
    arc(shown, guide, target(path, emote, t, depth, arm.sign), progress, depth, 1, weight)
    shape(shown.shape, emote, progress, weight)
    arm.path, arm.amount = path, max(arm.amount, ease(progress, 0, 1) * weight)
end

return Path
