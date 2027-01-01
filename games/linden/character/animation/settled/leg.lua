local Goal = require("games.linden.character.animation.settled.goal")
local Limb = require("games.linden.character.animation.limb")
local Rotation = require("games.linden.character.animation.rotation")
local Leg = {}
Leg.__index = Leg
local abs, cos, min, max, pi, sin, sqrt = math.abs, math.cos, math.min, math.max, math.pi, math.sin, math.sqrt

-- Height of the axis a body rolls over on, in metres above the mattress.
local axis = 0.13
-- Height of an ankle that rests on its side.
local rest = 0.06
-- Say of the front of the thigh about the direction of the knee, in metres.
local front = 0.1

local function ease(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

local function numbers()
    return {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
end

-- One leg that can leave its usual place below a seat or on a mattress.
function Leg.new(pose, side, sign, foot)
    local function pivot(joint) return {pose:pivot(joint .. "_" .. side)} end
    return setmetatable({
        pose = pose, side = sign, foot = foot, names = {"thigh_" .. side, "calf_" .. side, "foot_" .. side}, ball = "ball_" .. side,
        limb = Limb.new(pivot("thigh"), pivot("calf"), pivot("foot"), {0, 0, -1}, {0, -1, 0}),
        from = numbers(), now = numbers(), goal = numbers(), toes = 0, fromToes = 0,
        out = {Rotation.new(), Rotation.new(), Rotation.new()},
    }, Leg)
end

-- Read the place the ordinary animation has given this leg. The toe direction leaves out the arch of the shoe. The knee
-- points to where it stands out between hip and ankle, and the front of the thigh decides for a straight leg.
function Leg:read(frame, out)
    local pose, arch = self.pose, self.foot.sole.pitch
    frame:read(pose, self.names[1])
    local hx, hy, hz = frame.px, frame.py, frame.pz
    local fx, fy, fz = frame:turn(0, 0, -front)
    local kx, ky, kz = pose:point(self.names[2], pose:pivot(self.names[2]))
    frame:read(pose, self.names[3])
    out[10], out[11], out[12] = Limb.unit(kx - (hx + frame.px) / 2 + fx, ky - (hy + frame.py) / 2 + fy, kz - (hz + frame.pz) / 2 + fz)
    local c, s = cos(arch), sin(arch)
    out[1], out[2], out[3] = frame.px, frame.py, frame.pz
    out[4], out[5], out[6] = frame:turn(0, s, -c)
    out[7], out[8], out[9] = frame:turn(0, -c, -s)
    return out
end

-- Turn a place and its directions around the axis of a lying body.
local function roll(numbers, angle, height)
    local c, s = cos(angle), sin(angle)
    for i = 1, 10, 3 do
        local lift = i == 1 and height or 0
        local x, y = numbers[i], numbers[i + 1] - lift
        numbers[i], numbers[i + 1] = x * c - y * s, x * s + y * c + lift
    end
end

-- Move from the space of the figure to the floor or the mattress, unless the sign turns this round.
local function shift(numbers, origin, sign)
    numbers[1], numbers[2], numbers[3] =
        numbers[1] + sign * origin.x, numbers[2] + sign * origin.y, numbers[3] + sign * origin.z
end

-- Remember what is on display, relative to the floor and to the way the body faces.
function Leg:keep(origin)
    for i = 1, 12 do self.from[i] = self.now[i] end
    shift(self.from, origin, 1)
    if origin.roll ~= 0 then roll(self.from, -origin.roll, axis) end
    self.fromToes = self.toes
end

-- Lift a foot over whatever lies between two places: first up, then across, and the other way round on the way down.
local function travel(from, goal, now, t)
    local way = sqrt((goal[1] - from[1])^2 + (goal[3] - from[3])^2)
    local climb = min(1, abs(goal[2] - from[2]) / 0.25)
    local early, late = ease(t / (1 - 0.35 * climb)), ease((t - 0.35 * climb) / (1 - 0.35 * climb))
    if goal[2] < from[2] then early, late = late, early end
    now[1], now[3] = from[1] + (goal[1] - from[1]) * late, from[3] + (goal[3] - from[3]) * late
    now[2] = from[2] + (goal[2] - from[2]) * early + min(0.05, 0.22 * way) * sin(pi * ease(t))
end

-- Move towards the goal. At the end of the way the leg simply follows it. "turned" is the roll of the finished pose.
function Leg:move(origin, turned, t, toes)
    local from, goal, now, weight = self.from, self.goal, self.now, ease(t)
    self.toes = self.fromToes + (toes - self.fromToes) * weight
    if t >= 1 then
        for i = 1, 12 do now[i] = goal[i] end
        return
    end
    shift(goal, origin, 1)
    if turned ~= 0 then roll(goal, -turned, axis) end
    travel(from, goal, now, t)
    for i = 4, 12 do now[i] = from[i] + (goal[i] - from[i]) * weight end
    if origin.roll ~= 0 then
        roll(now, origin.roll, axis)
        now[2] = max(now[2], rest)
    end
    shift(now, origin, -1)
end

local function rotate(pose, joint, q)
    pose:rotate(joint, Rotation.angles(q))
end

-- Bend the leg below the displayed pelvis. Inside a high shoe the foot points further down than the sole.
function Leg:solve(pelvis)
    local now, limb, out, arch = self.now, self.limb, self.out, self.foot.sole.pitch
    local root = limb.root
    local x, y, z = pelvis:rest(now[1], now[2], now[3])
    local ax, ay, az = Limb.unit(pelvis:back(now[4], now[5], now[6]))
    local nx, ny, nz = pelvis:back(now[7], now[8], now[9])
    nx, ny, nz = Limb.across(nx, ny, nz, ax, ay, az)
    local c, s = cos(arch), sin(arch)
    local bx, by, bz = pelvis:back(now[10], now[11], now[12])
    limb:solve(out, x - root[1], y - root[2], z - root[3], c*ax + s*nx, c*ay + s*ny, c*az + s*nz,
               c*nx - s*ax, c*ny - s*ay, c*nz - s*az, bx, by, bz)
    for i = 1, 3 do rotate(self.pose, self.names[i], out[i]) end
    self.pose:rotate(self.ball, arch + self.toes, 0, 0)
end

function Leg:aim(goal, origin, frame)
    Goal.place(goal, self.side, origin, frame, self.pose, self.goal)
end

return Leg
