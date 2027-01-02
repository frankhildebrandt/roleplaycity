local Torso = {}
Torso.__index = Torso
local sin, cos, pi, exp = math.sin, math.cos, math.pi, math.exp
local min, max, tau = math.min, math.max, 2 * math.pi

function Torso.new(pose)
    return setmetatable({pose = pose, speed = 0, surge = 0, bank = 0, lead = 0, approach = 0}, Torso)
end

-- Carry the speed of approach into a turn. Eyes and shoulders lead, the trunk banks into a bend and leans back on braking.
function Torso:balance(speed, turn, dt)
    if dt >= 0.25 then
        self.speed, self.surge, self.bank, self.lead, self.approach = speed, 0, 0, 0, speed
        return
    end
    self.speed = self.speed + (speed - self.speed) * (1 - exp(-4 * dt))
    local surge = max(-0.13, min(0.12, 0.05 * (speed - self.speed)))
    self.approach = max(speed, self.approach * exp(-1.3 * dt))
    local look = max(-0.36, min(0.36, 0.076 * turn / dt))
    self.lead = self.lead + (look - self.lead) * (1 - exp(-15 * dt))
    local bank = max(-0.17, min(0.17, 0.016 * self.approach * turn / dt))
    self.surge = self.surge + (surge - self.surge) * (1 - exp(-10 * dt))
    self.bank = self.bank + (bank - self.bank) * (1 - exp(-7 * dt))
end

-- Let the pelvis tip forward on heels while the feet carry weight. On the way back hips and shoulders
-- turn the other way.
function Torso:hips(now, frame, gait, act)
    local phase, body, idle = frame.phase, frame.body, frame.idle
    local shift = idle.shift * (1 - gait.move) * body
    self.tilt = -0.085 * gait.arch * body * (1 - frame.air) + act.tilt
    self.shift, self.pitch = shift, 0.18 * now.lean * body - 0.5 * act.bow + self.tilt
    local swivel = now.turn * cos(phase - tau * now.turned) * frame.course
    self.yaw = swivel * body + 0.030 * shift + idle.twist + 0.074 * act.transfer + act.twist
    self.roll = now.list * cos(phase - tau * now.listed) * body - 0.026 * shift + 0.35 * self.bank * body + idle.tilt + 0.042 * act.transfer + act.sway
    gait:turn(self.pitch, self.yaw, self.roll)
end

-- Counter the hips with the shoulders, bend the waist over the standing leg and keep the head level. A load steadies
-- the shoulders. "ease" releases the head from the chest, except while a hand stays at the face.
function Torso:apply(now, frame, face, act, ease)
    local pose, phase, body, seated, breath = self.pose, frame.phase, frame.body, frame.seated, frame.breath
    local idle = frame.idle
    local pulse = now.pulse * cos(2 * phase - 2 * tau * now.pulsed)
    local running = now.lean - pulse - self.surge - 0.21 * frame.brace
    local lean = (running + 0.055 * act.load - 0.06 * frame.air - 1.6 * frame.sink) * body
                 - 0.041 * seated + idle.lean - 0.19 * sin(pi * seated)
    local rest = lean - 0.18 * now.lean * body - 0.5 * act.bow
    local slouch = now.slouch * (body + 0.4 * seated) * ease
    local loose = body * (1 - 0.75 * act.load)
    local counter = now.twist * cos(phase - tau * now.twisted) * frame.course
    local yaw = counter * loose - 0.018 * self.shift + act.chest + 0.31 * frame.lead
    local lie = 0.012 * self.shift + 0.8 * self.bank * body + idle.lie - 0.055 * act.transfer + act.lean
    local roll = now.sway * cos(phase - tau * now.swayed) * loose + lie
    local waist = lie - now.waist * cos(phase - tau * now.bent) * loose
    local turn = yaw - self.yaw
    pose:rotate("spine_01", 0.52 * rest - 0.22 * slouch - self.tilt, 0.36 * turn, 0.7 * (waist - self.roll))
    pose:rotate("spine_02", 0.10 * rest - 0.22 * slouch + 0.45 * act.arch, 0.26 * turn, 0.3 * (waist - self.roll))
    pose:rotate("spine_03", 0.38 * rest - 0.40 * slouch + 0.014 * breath + 0.55 * act.arch, 0.38 * turn + 0.16 * frame.gaze, roll - waist)
    local level = (0.1 * act.bow - act.arch - lean) * ease
    local speech = face.speech * (0.048 * sin(6.4 * frame.beat) - 0.025)
    pose:rotate("neck_01", 0.30 * level - 0.10 * slouch + 0.37 * speech + 0.35 * act.pitch,
                0.27 * frame.gaze - 0.38 * yaw * ease + 0.38 * act.yaw, 0.4 * (act.roll - roll * ease))
    pose:rotate("head", frame.elevation + 0.56 * level + 0.80 * slouch - 0.012 * breath + 0.63 * speech + 0.65 * act.pitch + idle.nod
                        + now.nod * cos(2 * phase - 0.6) * body,
                0.57 * frame.gaze - 0.56 * yaw * ease + 0.62 * act.yaw,
                0.6 * (act.roll - roll * ease) + 0.021 * sin(1.16 * frame.beat) + idle.chin)
end

return Torso
