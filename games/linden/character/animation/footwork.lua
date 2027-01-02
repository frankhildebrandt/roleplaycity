local Track = require("games.linden.character.animation.dances.track")
local ease = require("games.linden.ease")
local Footwork = {}
local sin, cos, min, max, abs = math.sin, math.cos, math.min, math.max, math.abs
local sqrt, huge = math.sqrt, math.huge

-- World-aligned offsets and heights in units of the rig.
local function height(gait, x, z)
    local root = gait.root
    return (gait.terrain:height(root.x + x * root.scale, root.z + z * root.scale) - root.ground) / root.scale
end

local function copy(spot, other, pitch)
    spot.x, spot.y, spot.z, spot.yaw, spot.tilt = other.x, other.y, other.z, other.yaw, other.tilt
    spot.pitch = pitch or other.pitch
    return spot
end

-- A raised heel sweeps slightly behind the flat sole as it rolls down.
local heelSweep = 0.02

-- Probe the world bounds of the full step once. The toes can cross a corner
-- even when all four corners of a box aligned with the dancer miss it.
local function ledge(gait, snap)
    if not gait.terrain then return false end
    local root, foot, scale, dancing = gait.root, gait.feet[1], gait.scale, gait.dancing
    local span = dancing.routine.reach
    local reach = (span.out + dancing.wide) * scale + 0.04
    local front = foot.rest - foot.front - foot.sole.tip - (span.ahead + 0.022) * scale
    local back = foot.rest + foot.sole.heel + 0.032 + span.behind * scale
    -- Either foot can trail farther back after a long idle. After a gap in
    -- visibility the dance starts in the normal stance, without old footprints.
    if not snap then
        for _, shoe in ipairs(gait.feet) do
            local heel = shoe.at.z + shoe.sole.heel
            back = max(back, heel + (shoe.pitch < 0 and heelSweep or 0))
        end
    end
    local mid, depth = (front + back) / 2, (back - front) / 2
    local c, s = root.cos, root.sin
    local dx, dz = abs(c) * reach + abs(s) * depth, abs(s) * reach + abs(c) * depth
    local function drop(x, z)
        return abs(height(gait, mid * s + x, mid * c + z)) >= 0.10
    end
    local frontLeft, frontRight = drop(-dx, -dz), drop(dx, -dz)
    local backLeft, backRight = drop(-dx, dz), drop(dx, dz)
    -- Only a straight edge splits both diagonals. At a corner tap in place.
    local across = frontLeft ~= backRight and frontRight ~= backLeft
    return frontLeft or frontRight or backLeft or backRight, across and 0.055 * scale or 0
end

-- Keep the sole on the upper lip if it spans the riser. Step inwards only
-- when the heel, ball and toe still find support at the original height.
local function shorten(gait, foot, leg, snap, limit)
    local root, from, sole = gait.root, foot.from, foot.sole
    from.inset, from.drop, from.close = 0, 0, 0
    if from.tilt ~= 0 then return end
    local s, c = sin(root.yaw + from.yaw), cos(root.yaw + from.yaw)
    local side = gait.pose:pivot(leg.ball) - gait.pose:pivot(leg.foot)
    local function support(x)
        local u, v = x * root.cos + from.z * root.sin, from.z * root.cos - x * root.sin
        local heel = height(gait, u + s * sole.heel, v + c * sole.heel)
        local bx, bz = u + c * side - s * foot.front, v - s * side - c * foot.front
        local ball = height(gait, bx, bz)
        -- Plant the heel if the ball has no support or the roll would cross the riser.
        local back = sole.heel + heelSweep
        if from.pitch < 0 and (ball < heel or height(gait, u + s * back, v + c * back) > heel) then
            from.pitch = 0
        end
        local toe = height(gait, bx - s * sole.tip, bz - c * sole.tip) - sole.spring
        return max(heel, ball, toe)
    end
    local y = support(from.x)
    if y ~= from.y then from.pitch = 0 end
    from.drop, from.y = snap and 0 or max(0, from.y - y), y
    local room = max(0, foot.sign * from.x - 0.075 * gait.scale)
    local inset = foot.sign * min(limit, room)
    if inset ~= 0 and support(from.x - inset) == y then from.inset = inset end
end

local now = {out = 0, ahead = 0, turn = 0, heel = 0, up = 0, axis = 0}

-- Sample one foot of the dance. "up" counts the arc of a step and the height of a foot held in the air. In a skirt the
-- knee stays below the hem, so the lower leg swings up behind it instead.
local function sample(gait, i, time)
    local routine = gait.dancing.routine
    local key, t = Track.find(routine.feet[i], time * routine.rate)
    local last = key.previous
    for name in pairs(now) do
        now[name] = last[name] + (key[name] - last[name]) * t
    end
    now.up = now.up + 4 * t * (1 - t) * key.lift
    if gait.hem then now.ahead = now.ahead - (now.ahead + 0.14) * min(1, now.up / 0.2) end
    return now
end

-- Put the sole where the dance wants it. Turning and rolling leave the ball in place, so a planted foot never slides.
local function aim(gait, i, time, spot)
    local foot, scale, step = gait.feet[i], gait.scale, sample(gait, i, time)
    local leg, yaw = gait.legs[i], -foot.sign * step.turn
    local side = gait.pose:pivot(leg.ball) - gait.pose:pivot(leg.foot)
    local s, c = sin(yaw), cos(yaw)
    spot.x = foot.sign * (step.out + gait.dancing.wide) * scale + side - c * side + s * foot.front
    spot.z = foot.rest - step.ahead * scale + s * side + (c - 1) * foot.front
    if step.axis > 0 then
        spot.x = spot.x + (s * foot.front - c * side - spot.x) * step.axis
        spot.z = spot.z + (s * side + c * foot.front - spot.z) * step.axis
    end
    spot.yaw = yaw
    spot.y, spot.tilt = gait:ground(spot.x, spot.z, yaw, foot)
    spot.y = spot.y + step.up * scale
    spot.pitch = -min(step.heel, foot.flexion + 6 * step.up) - 1.7 * min(step.up, 0.05)
    spot.planted, spot.lift = step.up < 1e-9, step.up * scale
    return spot
end

local goal = {}

local function away(a, b)
    return sqrt((a.x - b.x)^2 + (a.z - b.z)^2)
end

-- Whether the whole figure turns while the feet would still find their way into the dance.
local function whirls(dancing, time)
    local spot = dancing.scratch
    spot.spin = 0
    dancing.routine.move(spot, time)
    local from = spot.spin
    dancing.routine.move(spot, time + 0.6)
    return spot.spin ~= from
end

-- Let the foot with less weight go first. The second one waits until the first has settled into its steps.
local function enter(gait, time)
    local dancing, feet = gait.dancing, gait.feet
    local routine, period = dancing.routine, dancing.routine.period
    local first = not feet[1].planted and 1 or not feet[2].planted and 2
    if not first then
        dancing.scratch.transfer = 0
        routine.move(dancing.scratch, time + 0.12)
        first = dancing.scratch.transfer > 0 and 1 or 2
    end
    local function span(i) return max(0.22, away(feet[i].from, aim(gait, i, time + 0.25, goal)) / (0.95 * gait.scale)) end
    local second, start = 3 - first, time
    dancing.enter[first] = {start = time, span = span(first)}
    local need = span(second)
    if routine.once and routine.pivot or whirls(dancing, time) then
        -- The whole body turns soon, so nobody may still stand on an old footprint.
        start = time + (routine.once and 0.08 or 0)
    elseif feet[second].planted then
        start = time + dancing.enter[first].span
        for at = start, start + period, 1 / 30 do
            local stands = true
            for share = 0, 1, 0.25 do stands = stands and aim(gait, first, at + share * need, goal).planted end
            if stands then start = at break end
        end
    end
    dancing.enter[second] = {start = start, span = need}
end

-- The stance to return to. Someone who just came into view has always stood like this.
local function stance(gait, foot)
    local spot = {x = foot.sign * gait.now.track * gait.scale, z = foot.rest - foot.sign * 0.032, yaw = -foot.sign * gait.now.splay, pitch = 0}
    spot.y, spot.tilt = gait:ground(spot.x, spot.z, spot.yaw, foot)
    return spot
end

-- Start each foot from its actual footprint, standing or in the middle of another dance.
local function begin(gait, routine, time, snap)
    local before = not snap and gait.dancing
    gait.dancing = {
        routine = routine, started = time, enter = {}, home = before and before.home or {}, scratch = {},
        wide = min(0.038, max(0, gait.now.track - 0.134)),
    }
    local dancing = gait.dancing
    for i, foot in ipairs(gait.feet) do
        -- After a walk the feet are still apart. Do not return to that stride at the end of the dance.
        if not before then
            local near = not snap and foot:strayed(gait) < 1.6
            dancing.home[i] = near and copy({}, foot.at, foot.pitch) or stance(gait, foot)
        end
        if snap then copy(foot.from, dancing.home[i])
        elseif not (before and before.edge) then copy(foot.from, foot.at, foot.pitch) end
    end
    dancing.edge, dancing.limit = ledge(gait, snap)
    if dancing.edge then
        for i, foot in ipairs(gait.feet) do shorten(gait, foot, gait.legs[i], snap, dancing.limit) end
    elseif snap then
        for i = 1, 2 do dancing.enter[i] = {start = -huge, span = 1} end
    else
        enter(gait, time)
    end
end

-- Follow the dance, or step over into it from the old footprint. Foot:roll handles the toe hinge, the shoe last and
-- the slope before leg IK.
local function step(gait, i, time)
    local foot, way = gait.feet[i], gait.dancing.enter[i]
    local at, from, share = foot.at, foot.from, ease((time - way.start) / way.span)
    foot.swing, foot.close = 0, 0
    if time < way.start then return end
    aim(gait, i, time, goal)
    foot.close = share * (1 - min(1, goal.lift / (0.03 * gait.scale)))
    if share == 1 then
        foot.planted, foot.pitch = goal.planted, goal.pitch
        copy(at, goal)
        return
    end
    local arc = 4 * share * (1 - share) * min(0.042 * gait.scale, away(from, goal))
    for _, name in ipairs({"x", "y", "z", "yaw", "tilt"}) do at[name] = from[name] + (goal[name] - from[name]) * share end
    at.y, foot.pitch = at.y + max(0, arc - goal.lift * share), from.pitch + (goal.pitch - from.pitch) * share
    foot.planted = false
end

-- Dance on both footprints at an edge. Only one foot leaves the ground at a time and it barely clears it. A step
-- towards the other foot moves it inwards as long as it is in the air.
local function tap(gait, time, dt)
    local dancing, lifts = gait.dancing, {}
    for i = 1, 2 do lifts[i] = min(1, sample(gait, i, time).up / 0.04) end
    -- Lower a raised heel or a hovering foot before the first touch.
    local remain = 1 - ease((time - dancing.started) / 0.18)
    for i, foot in ipairs(gait.feet) do
        local at, from = foot.at, foot.from
        local lift, drop = max(0, lifts[i] - lifts[3 - i]) * (1 - remain), from.drop * remain
        if lift > 0 then
            local close = min(1, max(0, (0.184 - sample(gait, i, time).out) / 0.16))
            from.close = from.close + (close - from.close) * min(1, 24 * dt)
        end
        at.x, at.z, at.yaw = from.x - from.inset * from.close, from.z, from.yaw
        at.y, at.tilt = from.y + drop + 0.028 * lift * gait.scale, from.tilt
        foot.planted, foot.pitch = lift == 0 and drop == 0, from.pitch * remain
        foot.swing, foot.close = 0, 1
    end
end

-- Unwind into the two original footprints, one foot at a time. Never drag a planted sole along with the fading
-- transfer of weight, even if the player stops exactly on a tap.
local function settle(gait, dt)
    local dancing, done = gait.dancing, true
    dancing.settling = dancing.settling + dt
    for i, foot in ipairs(gait.feet) do
        local way, at, start, home = dancing.leave[i], foot.at, foot.to, dancing.home[i]
        local weight = ease((dancing.settling - way.start) / way.span)
        if dancing.settling >= way.start then
            local arc = 4 * weight * (1 - weight) * min(0.029 * gait.scale, way.span == 0 and 0 or away(start, home))
            for _, name in ipairs({"x", "y", "z", "yaw", "tilt"}) do at[name] = start[name] + (home[name] - start[name]) * weight end
            at.y, foot.pitch = at.y + arc, start.pitch + (home.pitch - start.pitch) * weight
            foot.planted, foot.close = weight == 1, dancing.edge and 1 or weight
        end
        done = done and weight == 1
    end
    if done then gait.dancing = nil end
end

local function last(gait, first)
    local dancing = gait.dancing
    dancing.settling, dancing.leave = 0, {}
    for i, foot in ipairs(gait.feet) do
        copy(foot.to, foot.at, foot.pitch)
        dancing.leave[i] = {start = 0, span = max(0.24, away(foot.at, dancing.home[i]) / (0.95 * gait.scale))}
    end
    local second = 3 - first
    if gait.feet[second].planted then dancing.leave[second].start = dancing.leave[first].span end
end

-- If the player walks off, start the next swing at the lifted foot's current position.
local function walk(gait, first)
    local moving, standing = gait.feet[first], gait.feet[3 - first]
    gait.phase = (gait.now.contact + (first == 1 and 0 or 0.5)) % 1
    gait.dancing, gait.still, gait.restless = nil, false, true
    gait.feet[1].phase, gait.feet[2].phase = gait.phase, (gait.phase + 0.5) % 1
    if not standing.planted then
        local at = standing.at
        at.y, at.tilt = gait:ground(at.x, at.z, at.yaw, standing)
    end
    moving.planted, standing.planted, moving.afterTap = true, true, true
end

-- The lower foot on a step leaves no reach for rising onto the balls or for a long way ahead or aside.
local function restrain(gait)
    local side = 0.095 * gait.scale
    gait.dip, gait.ahead, gait.sway = max(0, gait.dip), 0.3 * gait.ahead, max(-side, min(side, gait.sway))
end

-- Returns whether the feet belong to a dance. Gives the ordinary gait control again once the stance has settled or
-- the player moves. Somebody roaming across the floor dances with the upper body and walks below it.
function Footwork.update(gait, act, dt, seated, roaming)
    local left, right = gait.feet[1], gait.feet[2]
    local dancing, snap = gait.dancing, dt >= 0.25
    local routine = seated == 0 and not roaming and act.emote.feet and act.emote
    if routine then
        if snap or not dancing or dancing.settling or dancing.routine ~= routine then
            if not snap and not dancing and (not left.planted or not right.planted or left.tread) then return false end
            begin(gait, routine, act.time, snap)
        end
        if gait.dancing.edge then
            restrain(gait)
            tap(gait, act.time, dt)
        else
            step(gait, 1, act.time)
            step(gait, 2, act.time)
        end
        return true
    end
    if not dancing then return false end
    local first = (not left.planted or right.planted and abs(left.at.x) < abs(right.at.x)) and 1 or 2
    if snap or roaming or gait.move > 0 then
        walk(gait, first)
        return false
    end
    if dancing.edge then restrain(gait) end
    if not dancing.settling then last(gait, first) end
    settle(gait, dt)
    return true
end

return Footwork
