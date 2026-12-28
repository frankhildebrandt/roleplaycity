local Plan = require("games.linden.walkways.plan")
local ease = require("games.linden.character.interactions.pose").ease
local max, min, floor, cos, sin = math.max, math.min, math.floor, math.cos, math.sin

local back = 0.06

-- Pick a tread uphill of the sole centre and leave room for the toe to roll.
local function contact(site, v, guide)
    local half = Plan.tread/2
    local second = v > -site.deck - site.run - Plan.landing/2
    local start = second and -site.deck - site.run or -site.length
    local distance = v - start + guide
    if distance < 0 then return min(v, start - half - back) end
    if distance >= site.run then return max(v, start + site.run + half - back) end
    return start + (floor(distance/Plan.tread) + 0.5)*Plan.tread - back
end

-- Carry the toe over the edge of a landing, even when a long stride spans several steps.
local function surface(site, root, anchor)
    return (Plan.rise(site, anchor + back) - root.ground)/root.scale
end

-- On the way down, measure from the ankle so the next tread stays within reach.
-- Ease the predicted landing towards its tread. Lock that tread through stance and push-off, including
-- the first frame after release. Small corrections to the predicted root must never move a planted foot.
local function footprint(foot, at, gait, site, lock, dt)
    local root = gait.root
    local mid = cos(root.yaw+at.yaw)*(foot.front+0.018)/2
    local dz = root.cos*at.z - root.sin*at.x - mid
    local v = (root.z + dz*root.scale - site.z)*site.facing
    local guide = 0.125 + max(0, mid*root.scale*site.facing)
    local goal = contact(site, v, guide)
    local hold = Plan.tread + back*max(0, -root.cos*site.facing)
    local margin = at == foot.to and foot.swing <= 0.5 and 0.19 or hold
    margin = margin + (0.21-margin)*gait.run
    if lock.anchor and (not dt or goal ~= v and math.abs(v-lock.anchor+guide-back) < margin) then
        goal = lock.anchor
    end
    lock.anchor = goal
    if dt and lock.aim then
        goal = lock.aim + (goal-lock.aim)*min(1, 30*dt + 0.55*ease(foot.swing, 0.80, 0.99))
    end
    lock.aim = dt and goal
    local shift = (goal - v)*site.facing/root.scale
    return at.x - root.sin*shift, surface(site, root, goal), at.z + root.cos*shift
end

-- Leave the upper tread early enough to keep the trailing knee below the hip.
-- Uphill the running cycle already lifts the foot, so taper the added arc in mid-swing.
local function swing(s, stance, rise)
    local t, wave = ease(s, 0.035, 0.965), sin(math.pi*s)
    local run = 1 - ease(stance, 0.35, 0.55)
    local arc = min(0.20, 1.15*math.abs(rise))*wave^0.60
    if rise < 0 then
        t = max(t, s + 0.08*wave)
        return t, arc*(1 - 0.45*s)
    end
    return t, arc*(1 - 0.7*run*wave^2)
end

-- Land flat going up and on the forefoot going down. Preserve the walking cycle's heel strike.
local function place(foot, gait, site, dt)
    local point = foot.tread or {leave = {}, land = {}}
    point.yaw, point.tilt = foot.at.yaw, 0
    if foot.planted then
        point.x, point.y, point.z = footprint(foot, foot.at, gait, site, point.land)
        point.leave.anchor = point.land.anchor
    else
        if not point.land.aim then point.land.anchor = nil end
        local x, y, z = footprint(foot, foot.from, gait, site, point.leave)
        local a, b, c = footprint(foot, foot.to, gait, site, point.land, dt)
        local t, arc = swing(foot.swing, gait.now.contact, b-y)
        local v = point.leave.anchor + (point.land.aim-point.leave.anchor)*t
        point.x, point.z = x + (a-x)*t, z + (c-z)*t
        point.y = surface(site, gait.root, v) + arc
    end
    point.pitch = foot.pitch
    if foot.pitch > 0 then foot.pitch = -foot.pitch*max(0, gait.root.cos*site.facing) end
    foot.at, foot.tread = point, foot.at
end

-- The walking cycle retains its continuous targets. Only the leg solver sees discrete footprints.
return function(gait, now, leap, seated, drop, dt)
    local root = gait.root
    local site = gait.terrain and gait.terrain.level == Plan.level and Plan.locate(root.x, root.z)
    if not site or (root.z-site.z)*site.facing > -site.deck+1 then
        if gait.feet[1].tread then gait.feet[1].tread, gait.feet[2].tread = nil, nil end
        return gait:stand(now, leap, seated, drop, dt)
    end
    for _, foot in ipairs(gait.feet) do
        if dt >= 0.25 then foot.tread = nil end
        place(foot, gait, site, dt)
    end
    local height = gait:stand(now, leap, seated, drop, dt)
    for _, foot in ipairs(gait.feet) do
        foot.pitch = foot.at.pitch
        foot.at, foot.tread = foot.tread, foot.at
    end
    return height
end
