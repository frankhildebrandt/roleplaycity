-- How a figure wears cuffs and an ankle monitor: both hands close together in front of the belly or behind the back, a ring
-- around every wrist and a short chain in between, or the tie of civilians around both. The monitor is a strap with a flat
-- case above the right ankle.
local Arm = require("games.linden.character.animation.arm")
local Bindings = require("games.linden.police.bindings")
local Hand = require("games.linden.character.animation.settled.hand")
local Materials = require("games.linden.scenery.materials")
local Shackled = {}
Shackled.__index = Shackled
local steel, edge = Materials.iron + 0xa9b2b6, Materials.iron + 0x6d777c
local min, max, sqrt, acos, atan = math.min, math.max, math.sqrt, math.acos, math.atan2
local hand = {0.34, 0.40, 0.44, 0.48, -0.02, 0.05, 0.04, 0.12, 0.30}
local goals = {
    {"pelvis", 0.050, 0.135, 0.215, fingers = {-0.34, -0.30, 1}, palm = {-1, 0.05, -0.25}, elbow = {0.75, -1, -0.55}},
    {"pelvis", 0.055, 0.060, -0.165, fingers = {-0.42, -1, -0.10}, palm = {0.10, 0.02, -1}, elbow = {0.85, 0.10, -1},
     forward = -0.10},
}
-- Nobody holds up the hands while unconscious. In front they rest flat on the belly.
local limp = {"pelvis", 0.055, 0.150, 0.185, fingers = {-0.20, -1, -0.12}, palm = {-0.15, 0, -1}, elbow = {1, -0.35, -0.60}}
local sight, span, cache, bracelet, link = 30, 0.2, {}, nil, nil

local function solve(pose, body)
    if not cache[body] then
        local arm = Arm.new(pose)
        local front, behind = arm:reach(goals[1]), arm:reach(goals[2])
        cache[body] = {{front, behind}, {arm:reach(limp), behind}}
    end
    return cache[body]
end

function Shackled.new(pose, body)
    local hands = {left = Hand.new(pose, nil, "l", -1), right = Hand.new(pose, nil, "r", 1)}
    local keys, lying = unpack(solve(pose, body))
    return setmetatable({pose = pose, keys = keys, lying = lying, hands = hands, amount = 0}, Shackled)
end

function Shackled:update(state, dt)
    self.kind = state.cuffs or self.kind
    local target = state.cuffs and 1 or 0
    local step = dt / 0.45
    self.amount = self.amount < target and min(target, self.amount + step) or max(target, self.amount - step)
    self.cuffs, self.tie, self.monitor = state.cuffs, state.tie, state.monitor
end

-- Called after all gestures, because none of them gets the hands apart.
function Shackled:reach(arm, mix, free)
    local weight = self.amount * free
    if weight > 0 then mix(arm.shown, self.keys[self.kind], hand, weight * weight * (3 - 2 * weight)) end
end

-- A bed or a seat in a car turns the arms once more after the gestures. Bring both hands back together on the skeleton.
function Shackled:bind(arms)
    if self.amount == 0 then return end
    for side, one in pairs(self.hands) do
        one:read(arms[side].shown)
        self:reach(one, arms.mix, 1)
        one:write(one.shown, hand, 1)
    end
end

local function ring()
    if bracelet then return bracelet end
    local g, radius, inner = Geometry.new(), 0.039, 0.034
    g:tube(0, -0.006, 0, 0, 0.006, 0, radius, radius, 20, steel)
    g:tube(0, 0.006, 0, 0, 0.0061, 0, radius, inner, 20, edge)
    g:tube(0, -0.0061, 0, 0, -0.006, 0, inner, radius, 20, edge)
    g:box(0, 0, -radius, 0.026, 0.019, 0.014, steel)
    g:upload()
    bracelet = g
    return g
end

local function chain()
    if link then return link end
    link = Geometry.new()
    for side = -1, 1, 2 do link:box(0.0052 * side, 0, 0, 0.0030, 0.0032, 0.021, steel) end
    for side = -1, 1, 2 do link:box(0, 0, 0.0100 * side, 0.0120, 0.0032, 0.0030, steel) end
    link:upload()
    return link
end

-- A mesh around the end of a bone, whose axis it follows. The rest pose gives both.
local function clasp(renderer, pose, joint, mesh, from, to, back)
    local ax, ay, az = pose:pivot(from)
    local bx, by, bz = pose:pivot(to)
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local length = sqrt(dx*dx + dy*dy + dz*dz)
    dx, dy, dz = dx / length, dy / length, dz / length
    local x, y, z = bx - dx * back, by - dy * back, bz - dz * back
    renderer:attach(mesh, pose, joint, x, y, z, atan(dx, dz), acos(max(-1, min(1, dy))), 0)
    return pose:point(joint, x, y, z)
end

-- Links between two points of the body, hanging through as far as the ground allows.
local function hang(renderer, motion, a, b, sag)
    local scale, c, s = motion.scale, math.cos(motion.yaw), math.sin(motion.yaw)
    local base = motion.ground + motion.offset
    local function place(t)
        local x, y, z = a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
        x, y, z = x * scale, base + y * scale - sag * 4 * t * (1 - t), z * scale
        return motion.x + x*c + z*s, max(motion.ground + 0.006, y), motion.z + z*c - x*s
    end
    local length = sqrt((a[1]-b[1])^2 + (a[2]-b[2])^2 + (a[3]-b[3])^2)
    local count = max(2, min(26, math.ceil((length + 2 * sag) / 0.019)))
    local x, y, z = place(0)
    for i = 1, count do
        local u, v, w = place(i / count)
        local dx, dy, dz = u - x, v - y, w - z
        renderer:draw(chain(), (x + u) / 2, (y + v) / 2, (z + w) / 2, atan(dx, dz),
            -atan(dy, sqrt(dx*dx + dz*dz)), i % 2 * math.pi / 2)
        x, y, z = u, v, w
    end
end

local strap, lamps
local rubber, case, label = 0x1d2124, 0x2a2f33, Materials.iron + 0x8d979b

-- The lamp shines green inside of the permitted area and red outside of it.
local function device()
    if strap then return strap, lamps end
    strap, lamps = Geometry.new(), {}
    strap:tube(0, -0.014, 0, 0, 0.014, 0, 0.066, 0.066, 22, rubber)
    strap:box(0.073, 0, 0, 0.024, 0.052, 0.062, case)
    strap:box(0.0855, -0.010, 0, 0.002, 0.018, 0.040, label)
    strap:upload()
    for i, color in ipairs({0x38e07a, 0xff3326}) do
        lamps[i] = Geometry.new()
        lamps[i]:box(0.086, 0.014, 0.018, 0.004, 0.009, 0.009, Materials.signal + color)
        lamps[i]:upload()
    end
    return strap, lamps
end

-- The chain joins the rings once the hands are together. While the cuffs still close it would run through the body.
local function cuffs(renderer, pose, motion, near)
    local ends = {}
    for i, side in ipairs({"_l", "_r"}) do
        ends[i] = {clasp(renderer, pose, "lowerarm" .. side, ring(), "lowerarm" .. side, "hand" .. side, 0.020)}
    end
    local a, b = ends[1], ends[2]
    local together = (a[1]-b[1])^2 + (a[2]-b[2])^2 + (a[3]-b[3])^2 < span^2
    if near and together then hang(renderer, motion, a, b, 0.012) end
end

function Shackled:draw(renderer, motion, look, distance, time)
    if not self.cuffs and not self.monitor or distance and distance > sight then return end
    local near = not distance or distance < 9
    if self.tie then Bindings.draw(renderer, self.pose, look, self.tie, near)
    elseif self.cuffs then cuffs(renderer, self.pose, motion, near) end
    if not self.monitor then return end
    local body, lights = device()
    clasp(renderer, self.pose, "calf_r", body, "calf_r", "foot_r", 0.085)
    if time % 1 < (self.monitor == 2 and 0.5 or 0.12) then
        clasp(renderer, self.pose, "calf_r", lights[self.monitor], "calf_r", "foot_r", 0.085)
    end
end

return Shackled
