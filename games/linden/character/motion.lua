local Gait = require("games.linden.character.gait")
local Gesture = require("games.linden.character.gesture")
local Grip = require("games.linden.character.grip")
local Expression = require("games.linden.character.expression")
local Stature = require("games.linden.character.stature")
local Motion = {eyeHeight = Stature.eyeHeight}
Motion.__index = Motion

local sin, cos, pi = math.sin, math.cos, math.pi
local min, max = math.min, math.max

local function ease(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Closed-form critical damping keeps the loose ends stable at uneven frame rates.
local function spring(value, speed, target, frequency, dt)
    local x = value - target
    local motion = (speed + frequency * x) * dt
    local decay = math.exp(-frequency * dt)
    return target + (x + motion) * decay, (speed - frequency * motion) * decay
end

function Motion.new(pose, body, height, collar)
    local scale = Stature.scale(body, height)
    return setmetatable({
        pose = pose, body = body, collar = collar, gait = Gait.new(pose), face = Expression.new(),
        height = Stature.eyeHeight(body, false, height), scale = scale, drop = Stature.seatDrop(body, scale),
        standing = {}, sitting = {}, hold = Grip.new(body),
        roll = 0, rollSpeed = 0, tip = 0, tipSpeed = 0, lift = 0, liftSpeed = 0,
    }, Motion)
end

function Motion:hair(yaw, dt, phase)
    local turn = (yaw - (self.hairYaw or yaw) + pi) % (2 * pi) - pi
    local rate = max(-4, min(4, turn / max(dt, 0.001)))
    local move, run = self.gait.move, self.gait.run
    local sweep = -0.105 * rate + (0.12 + 0.16 * run) * move * sin(phase)
    local bounce = move * (-0.078 - 0.15 * run + 0.16 * cos(2 * phase))
    self.roll, self.rollSpeed = spring(self.roll, self.rollSpeed, sweep, 17, dt)
    self.tip, self.tipSpeed = spring(self.tip, self.tipSpeed, self.roll, 14, dt)
    self.lift, self.liftSpeed = spring(self.lift, self.liftSpeed, bounce, 16, dt)
    self.hairYaw = yaw
    local root, ends = self.lift, self.lift * 0.38
    if self.collar then
        -- Clear the collar as the head turns, then bend the ends back towards the waist.
        local angle = self.collar + 0.06 * move
        root = min(0, root) - angle - 1.2 * max(0, self.face.pitch) - 0.16 * math.abs(self.face.yaw)
        ends = ends + angle * (self.body == 1 and 0.55 or 0.78)
    end
    self.pose:rotate("hair", root, 0, self.roll)
    self.pose:rotate("ends", ends, 0, self.tip * 0.80)
end

-- Interpolate only the visible skeleton. The server and collision system retain the actual seat.
function Motion:place(player, dt)
    local seated = player.state.sitting
    local current = seated and self.sitting or self.standing
    current.x, current.z, current.yaw = player.x, player.z, player.yaw
    local target = seated and 1 or 0
    self.seat = min(1, max(0, (self.seat or target) + (2 * target - 1) * dt / 0.41))
    local blend = ease(self.seat)
    self.seated, self.eyeY = blend, self.height - self.drop * self.scale * blend
    local a, b = self.standing, self.sitting
    if blend == target then
        self.x, self.z, self.yaw = player.x, player.z, player.yaw
    else
        self.x = a.x + (b.x - a.x) * blend
        self.z = a.z + (b.z - a.z) * blend
        self.yaw = a.yaw + ((b.yaw - a.yaw + pi) % (2 * pi) - pi) * blend
    end
    return blend
end

-- Update once before both render passes. Snaps between seats do not add walking distance.
function Motion:apply(player, time, actors, world)
    local dt = self.time and time - self.time or 1
    if dt <= 0 or dt > 0.25 then dt = 1 end
    local state, distance = player.state, player.distance or 0
    local travel = max(0, distance - (self.distance or 0))
    self.time, self.distance = time, distance
    local seated = self:place(player, dt)
    local elapsed = 2 - state.wave
    local wave = ease(elapsed / 0.32) * ease(state.wave / 0.40)
    local pose, gait, face = self.pose, self.gait, self.face
    self.hold:update(state.device, dt)
    self.offset = gait:apply(player.speed, travel / self.scale, seated, self.drop) * self.scale
    self.blink, self.jaw, self.smile, self.brow = face:apply(pose, player, time, dt, wave, actors, world)

    local phase, beat = 2 * pi * gait.phase, time + player.id * 1.91
    local breath = sin(beat * 1.76) + 0.18 * sin(beat * 3.52)
    local sway = sin(beat * 0.91) * 0.018 * (1 - gait.move) + 0.043 * gait.move * cos(phase - 1.07)
    local twist = gait.move * cos(phase + 0.27)
    local lean = -0.085 * gait.move - 0.18 * gait.run - 0.041 * seated - 0.19 * sin(pi * seated)
    local nod = face.speech * (0.048 * sin(beat * 6.4) - 0.025)
    pose:rotate("spine_01", 0.62 * lean, -0.062 * twist, sway)
    pose:rotate("spine_03", 0.38 * lean + 0.014 * breath, 0.18 * twist + face.yaw * 0.16, -0.54 * sway)
    local balance = 1 - self.hold.ear
    pose:rotate("neck_01", -0.28 * lean * balance + nod * 0.37, face.yaw * 0.27, -0.2 * sway)
    pose:rotate("head", face.pitch - 0.56 * lean * balance - 0.012 * breath + nod * 0.63,
                face.yaw * 0.57 - 0.10 * twist * balance, 0.021 * sin(beat * 1.16) + 0.05 * wave)
    Gesture.apply(pose, self.body, gait, seated, wave, elapsed, breath, self.hold)
    self:hair(self.yaw + face.yaw, dt, phase)
end

return Motion
