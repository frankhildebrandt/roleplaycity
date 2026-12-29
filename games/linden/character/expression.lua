local Look = require("games.linden.character.look")
local Levels = require("games.linden.levels")
local Stature = require("games.linden.character.stature")
local Expression = {}
Expression.__index = Expression
local sin, exp, pi = math.sin, math.exp, math.pi
local min, max = math.min, math.max

local function smooth(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Use the local pose, including shoes and the chair transition, once a new arrival has been animated.
local function eyes(actor, world)
    local y = actor.eyeY
    if not y then
        local body, height = Look.size(actor.state.look)
        y = Stature.eyeHeight(body, actor.state.sitting, height)
    end
    y = world:height(actor.x, actor.z) + y
    return {x = actor.x, y = y, z = actor.z}
end

-- Only turn toward visible people in front of us. Give the active speaker priority.
local function focus(player, actors, world)
    if player.state.device == 3 then return 0, 0 end
    if player.state.device then return -0.06, -0.66 end
    if not actors or player.speed > 0.8 then return 0, 0 end
    local from, best, yaw, pitch = eyes(player, world), 36, 0, 0
    for _, other in pairs(actors) do
        local dx, dz = other.x - player.x, other.z - player.z
        local distance = dx * dx + dz * dz
        local speaking = (other.level or 0) > 0.01
        local score = distance * (speaking and 0.13 or 1)
        if distance > 0 and distance < (speaking and 36 or 10) and score < best and Levels.same(player, other) then
            local turn = (math.atan2(-dx, -dz) - player.yaw + pi) % (2 * pi) - pi
            local to = eyes(other, world)
            if math.abs(turn) < 1.15 and world:trace(from, to) == 1 then
                best, yaw = score, turn
                pitch = math.atan2(to.y - from.y, math.sqrt(distance))
            end
        end
    end
    return yaw, pitch
end

local function blink(id, time)
    local beat = 3.2 + id % 5 * 0.41
    local cycle = (time + id * 1.73) % (beat * 3)
    local function close(t)
        return smooth(t / 0.091) * (1 - smooth((t - 0.112) / 0.144))
    end
    return close(cycle) + close(cycle - beat - 0.62) + close(cycle - 2 * beat + 0.25)
           + close(cycle - 2 * beat - 0.09) * 0.85
end

function Expression.new()
    return setmetatable({speech = 0, yaw = 0, pitch = 0, eyeYaw = 0, eyePitch = 0, aside = 0, above = 0}, Expression)
end

-- The current gesture sets the mood. While it moves the head, the eyes stay on their target.
function Expression:apply(pose, player, time, dt, act, actors, world)
    local finder = player.viewfinder
    if finder and finder.selfie then
        self.goal, self.elevation, self.refresh = -finder.turn, finder.tilt, nil
    elseif not self.refresh or time >= self.refresh or dt >= 0.25 or self.device ~= player.state.device then
        self.device = player.state.device
        self.goal, self.elevation = focus(player, actors, world)
        self.refresh = time + 0.13
    end
    local beat = time + 1.9 * player.id
    local glance = 0.044 * math.tanh(6 * sin(beat * 1.62)) + 0.026 * sin(beat * 0.65)
    local gaze = self.goal + self.aside + glance
    local elevation = max(player.state.device and -0.66 or -0.43, min(0.39, self.elevation + self.above)) + 0.017 * sin(beat * 1.34)
    local head, eye = 1 - exp(-7 * dt), 1 - exp(-28 * dt)
    self.yaw = self.yaw + (0.63 * gaze - self.yaw) * head
    self.pitch = self.pitch + (0.52 * elevation - self.pitch) * head
    self.eyeYaw = self.eyeYaw + (max(-0.36, min(0.36, gaze - self.yaw)) - self.eyeYaw) * eye
    self.eyePitch = self.eyePitch + (elevation - self.pitch - self.eyePitch) * eye
    local down, aside = self.eyePitch - 0.6 * act.pitch, self.eyeYaw - 0.8 * act.yaw
    pose:rotate("eye_l", down, aside - 0.011, 0)
    pose:rotate("eye_r", down, aside + 0.011, 0)

    local level = min(1, max(0, (player.level or 0) - 0.004) * 9.5)
    local rate = level > self.speech and 32 or 14
    self.speech = self.speech + (level - self.speech) * (1 - exp(-rate * dt))
    local shut = blink(player.id, time)
    local jaw = self.speech * (0.82 + 0.18 * sin(beat * 22.7))
    local smile = 0.14 + 0.04 * sin(beat * 0.93) + act.smile + 0.07 * self.speech
    local brow = 0.10 + act.brow + self.speech * (0.38 + 0.17 * sin(beat * 5.3))
    local lid = 0.085 + act.squint
    return lid + (1 - lid) * shut, jaw, max(0, smile) * (1 - shut), max(0, brow) * (1 - shut)
end

return Expression
