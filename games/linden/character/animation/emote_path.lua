local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local Track = require("games.linden.character.animation.dances.track")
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

-- Dances share many of their goals, so solve each one only once.
local function shared(arm, goal)
    arm.solved = arm.solved or {}
    arm.solved[goal] = arm.solved[goal] or key(arm, goal)
    return arm.solved[goal]
end

function Path.solve(arm, goals)
    local guides = {up = shared(arm, goals.up), down = shared(arm, goals.down), track = goals.track, flow = goals.flow}
    if not goals.track then
        guides[1], guides[2] = key(arm, goals[1]), key(arm, goals[2])
        return guides
    end
    for _, stop in ipairs(goals.track) do guides[stop.goal] = shared(arm, stop.goal) end
    return guides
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

local third, fourth = Rotation.new(), Rotation.new()

-- Pass through the keys without stopping, as far as the dance flows. The tangent at each key follows its neighbours.
local function glide(turn, path, stop, i, depth, way)
    local last, following = stop.previous, stop.following
    local a = fitted(first, path[last.previous.goal], i, depth)
    local b = fitted(second, path[last.goal], i, depth)
    local c = fitted(third, path[stop.goal], i, depth)
    local d = fitted(fourth, path[following.goal], i, depth)
    local before, after = path.flow * stop.span / (last.span + stop.span), path.flow * stop.span / (stop.span + following.span)
    local function near(q) return q[1]*b[1] + q[2]*b[2] + q[3]*b[3] + q[4]*b[4] < 0 and -1 or 1 end
    local sa, sc, sd = near(a), near(c), near(d)
    local u, v = way * way, way * way * way
    local h2, h1, t1, t2 = 3*u - 2*v, 1 - 3*u + 2*v, v - 2*u + way, v - u
    local length = 0
    for k = 1, 4 do
        local pa, pb, pc, pd = a[k] * sa, b[k], c[k] * sc, d[k] * sd
        turn[k] = h1 * pb + h2 * pc + t1 * before * (pc - pa) + t2 * after * (pd - pb)
        length = length + turn[k]^2
    end
    length = 1 / math.sqrt(length)
    for k = 1, 4 do turn[k] = turn[k] * length end
end

-- Follow the keys of a dance. The wrist can trail the forearm.
local function follow(path, emote, t, depth)
    local stop, share, way = Track.find(path.track, t * emote.rate)
    for i = 1, 3 do
        if i == 3 and emote.trail then stop, share, way = Track.find(path.track, (t - emote.trail) * emote.rate) end
        if path.flow > 0 and share < 1 then
            glide(goal[i], path, stop, i, depth, way)
        else
            fitted(goal[i], path[stop.previous.goal], i, depth)
            Rotation.mix(goal[i], fitted(second, path[stop.goal], i, depth), share)
        end
        if i == 1 then
            local a, b = path[stop.previous.goal], path[stop.goal]
            goal.forward, goal.raise = a.forward + (b.forward - a.forward) * share, a.raise + (b.raise - a.raise) * share
        end
    end
    return goal
end

-- Keep the beat while the hand approaches or leaves. The wrist can trail the sweep of the elbow.
local function target(path, emote, t, depth, sign)
    if path.track then return follow(path, emote, t, depth) end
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

-- Curl the fingers independently of the arm. Each hand can have a shape of its own. For a thumbs-up, close the fist before extending the thumb.
local function shape(shown, emote, side, progress, amount)
    local hand = Hands[type(emote.shape) == "table" and emote.shape[side] or emote.shape]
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

local function carryOn(arm, coast)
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
        arc(shown, arm.last.down, carryOn(arm, act.coast), act.past, depth, arm.height, reach)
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
    shape(shown.shape, emote, arm.name, progress, weight)
    arm.path, arm.amount = path, max(arm.amount, ease(progress, 0, 1) * weight)
end

return Path
