local Dance = require("games.linden.gestures.dance")
local Poses = require("games.linden.character.animation.emote_poses")
local sin, cos, pi = math.sin, math.cos, math.pi
local min, max, abs = math.min, math.max, math.abs
local StepTouch = {
    label = "Tanzen", side = "both", loop = true, sustain = true, span = 0.46, release = 0.44,
    available = Dance.available, arm = Poses.dance, shape = "soft", trail = 0.053,
}

-- The arm opposite the supporting leg comes up. Both elbows rebound on the offbeat.
function StepTouch.beat(t, sign)
    return 0.50 + 0.34 * sign * cos(pi * (t - 0.07)) + 0.15 * cos(4 * pi * (t - 0.21))
end

-- Four beats in two seconds. Settle into the knees just after contact, then let the chin follow.
function StepTouch.move(p, t)
    local side, bounce = cos(pi * t), cos(4 * pi * (t - 0.05))
    p.transfer = -1.08 * math.tanh(1.65 * side)
    p.dip = 0.045 + 0.018 * bounce - 0.004 * cos(2 * pi * t)
    p.bow, p.chest = 0.052 + 0.019 * bounce, 0.14 * cos(pi * (t - 0.08)) + 0.035 * sin(2 * pi * t)
    p.pitch, p.yaw, p.roll = 0.012 - 0.058 * cos(4 * pi * (t - 0.10)), 0.07 * side, 0.036 * sin(pi * (t - 0.16))
    p.smile, p.brow, p.squint = 0.46 + 0.09 * side, 0.21 - 0.09 * bounce, 0.06 + 0.03 * side
end

local function ease(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Start each foot from its actual idle footprint. A new observer can sample the loop directly.
local function begin(gait, t, snap)
    local width = min(0.222, max(0.184, gait.now.track + 0.05))
    gait.dancing = {width = width, started = t}
    local first = math.ceil(2 * (t + 0.43)) / 2
    for i, foot in ipairs(gait.feet) do
        local from, at = foot.from, foot.at
        if snap then
            from.x, from.z = foot.sign * gait.now.track * gait.scale, foot.rest - foot.sign * 0.032
            from.yaw = -foot.sign * gait.now.splay
            from.y, from.tilt = gait:ground(from.x, from.z, from.yaw, foot)
            from.first = -1
        else
            from.x, from.y, from.z, from.yaw, from.tilt = at.x, at.y, at.z, at.yaw, at.tilt
            from.pitch = foot.pitch
            local beat = first
            while (math.floor(beat) % 2 == 0) ~= (foot.sign == 1) do beat = beat + 0.5 end
            from.first, from.touch = beat, 0.20
            -- A delayed first packet can leave the support foot in a narrow idle stance.
            if beat == first and beat % 1 == 0 then
                local support = gait.feet[3 - i]
                from.touch = min(0.20, width + support.sign * support.at.x / gait.scale - 0.16)
            end
        end
    end
end

-- The tapping foot lifts twice, with a short, still ball contact in between. The other sole
-- stays flat. Foot:roll handles the toe hinge, the shoe last and the slope before leg IK.
local function step(gait, foot, t)
    local sign, at, from, scale = foot.sign, foot.at, foot.from, gait.scale
    local distance = abs((t + (sign == 1 and 1 or 0)) % 2 - 1)
    local close = ease((0.43 - distance) / 0.36)
    local travel = close
    if t < from.first then
        close = from.first % 1 == 0 and 1 or 0
        travel = ease((t - from.first + 0.43) / 0.36)
    end
    local arc = 4 * travel * (1 - travel)
    local reach = t < from.first + 0.5 and from.touch or 0.20
    local x = sign * (gait.dancing.width - reach * close) * scale
    local z = foot.rest - (0.014 * sign + 0.048 * close) * scale
    local yaw, pitch = -sign * (0.14 - 0.10 * close), -min(0.115, foot.flexion) * close
    if t < from.first then
        x, z = from.x + (x - from.x) * travel, from.z + (z - from.z) * travel
        yaw = from.yaw + (yaw - from.yaw) * travel
        pitch = from.pitch * (1 - ease((t - gait.dancing.started) / 0.26)) + pitch * travel
    end
    at.x, at.z, at.yaw = x, z - 0.016 * arc * scale, yaw
    at.y, at.tilt = gait:ground(x, at.z, yaw, foot)
    at.y = at.y + 0.043 * arc * scale
    foot.planted, foot.pitch, foot.swing = arc == 0, pitch - 0.075 * arc, 0
end

-- Unwind into the two original footprints, one foot at a time. Never drag a planted sole
-- along with the fading transfer of weight, even if the player stops exactly on a tap.
local function settle(foot, t, scale)
    local at, home, start = foot.at, foot.from, foot.to
    if t <= 0 then return end
    local weight = ease(t / 0.24)
    local arc = 4 * weight * (1 - weight)
    local lift = min(0.029 * scale, abs(home.x - start.x) + abs(home.z - start.z))
    at.x, at.z = start.x + (home.x - start.x) * weight, start.z + (home.z - start.z) * weight
    at.y = start.y + (home.y - start.y) * weight + lift * arc
    at.yaw, at.tilt = start.yaw + (home.yaw - start.yaw) * weight, start.tilt + (home.tilt - start.tilt) * weight
    foot.pitch, foot.planted = start.pitch * (1 - weight), weight == 1 or lift == 0
end

-- Give the ordinary gait control again once the stance has settled or the player moves.
function StepTouch.update(gait, act, dt, seated)
    local left, right = gait.feet[1], gait.feet[2]
    local dance, snap = gait.dancing, dt >= 0.25
    if act.emote == StepTouch and seated == 0 and (not dance or not dance.settling or snap) then
        if not dance or snap then
            if not snap and (not left.planted or not right.planted or left.tread) then return false end
            begin(gait, act.time, snap)
        end
        step(gait, left, act.time)
        step(gait, right, act.time)
        return true
    end
    if not dance then return false end
    local first = not left.planted or right.planted and abs(left.at.x) < abs(right.at.x)
    if not snap and gait.move == 0 then
        if not dance.settling then
            dance.settling, dance.leftFirst = 0, first
            for _, foot in ipairs(gait.feet) do
                local start, at = foot.to, foot.at
                start.x, start.y, start.z, start.yaw, start.tilt, start.pitch = at.x, at.y, at.z, at.yaw, at.tilt, foot.pitch
            end
        end
        local t = dance.settling + dt
        settle(left, t - (dance.leftFirst and 0 or 0.24), gait.scale)
        settle(right, t - (dance.leftFirst and 0.24 or 0), gait.scale)
        dance.settling = t
        if t >= 0.48 then gait.dancing = nil end
        return true
    end
    -- If the player walks off, start the next swing at the lifted foot's current position.
    gait.phase = (gait.now.contact + (first and 0 or 0.5)) % 1
    gait.dancing, gait.still, gait.restless = nil, false, true
    left.phase, right.phase = gait.phase, (gait.phase + 0.5) % 1
    left.planted, right.planted = true, true
    local moving = first and left or right
    moving.afterTap = true
    return false
end

return StepTouch
