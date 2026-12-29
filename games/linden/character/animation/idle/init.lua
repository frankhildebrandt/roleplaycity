local dressedWaist = require("games.linden.character.animation.idle.waist")
local Acts = require("games.linden.character.animation.idle.acts")
local Hands = require("games.linden.character.animation.hands")
local Reach = require("games.linden.character.animation.idle.reach")
local Rhythm = require("games.linden.character.animation.idle.rhythm")
local Rotation = require("games.linden.character.animation.rotation")
local Styles = require("games.linden.character.animation.idle.styles")
local Idle = {}
Idle.__index = Idle
local exp, min, max = math.exp, math.min, math.max
local noise, latest = Rhythm.noise, Rhythm.latest
-- Seconds a figure stands before it relaxes, until it is at ease, and until it is ready again.
local pause, settle, gather = 0.9, 1.6, 0.32

local function ease(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Everything is a function of the actor and the local clock, so nothing has to be sent.
function Idle.new(pose, body, look)
    local self = setmetatable({
        pose = pose, body = body, style = Styles[1], waited = 0, rise = 0, weight = 0, side = 0, shift = 0, hold = 0,
        tilt = 0, twist = 0, lie = 0, lean = 0, chin = 0, breath = 1, rate = 1,
        raise = 0, forward = 0, rock = 0, tap = 0, nod = 0,
    }, Idle)
    if look then self:fit(dressedWaist(look)) else self:fit(0.18) end
    return self
end

-- Keep hands on the surface of the body. The waist is half the width of the dressed hips in metres. Without one the
-- figure loosens its shoulders instead of touching itself.
function Idle:fit(waist, depth, base)
    self.arms = waist and Reach.fit(self.pose, self.body, waist, depth, base)
end

-- A device, a load, a gesture, a seat or an interaction owns the body. So does a turn, given in radians per second,
-- and the narrow tread of a stair.
local function free(player, turn, gait)
    local s = player.state
    return player.speed < 0.05 and math.abs(turn) < 0.4 and not gait.feet[1].tread and (s.wave or 0) == 0 and (s.remaining or 0) <= 0
           and (player.lift or s.lift or 0) < 0.03
           and not (s.sitting or s.device or s.carry or s.climb or s.bed or s.car or s.ragdoll or s.partner)
end

-- Take over slowly, let go at once. Another style waits until the last one has faded.
local function relax(self, player, turn, gait, dt)
    local style = Styles[player.state.walk] or Styles[1]
    if self.weight == 0 then self.style = style end
    if dt >= 0.25 then
        self.waited, self.rise = 0, 0
    elseif style == self.style and free(player, turn, gait) then
        self.waited = self.waited + dt
        if self.waited > pause then self.rise = min(1, self.rise + dt / settle) end
    else
        self.waited, self.rise = 0, max(0, self.rise - dt / gather)
    end
    self.weight = ease(self.rise)
end

-- Tell which leg carries how much during one spell, from -1 on the left to 1 on the right. Some spells stay near the middle.
local function leg(id, count)
    local share = noise(id, 2, count)
    return (count % 2 == 0 and 1 or -1) * (share < 0.2 and 0.15 or 0.5 + 0.5 * share)
end

-- Change the standing leg in about a second, as recorded people do. A bed carries both sides alike.
local function balance(self, player, time, dt)
    local id, goal = player.id, 0
    if not player.state.bed then
        local count, since = latest(id, 1, time, self.style.pace)
        local from, to = leg(id, count - 1), leg(id, count)
        goal = from + (to - from) * ease(since / (0.9 + 0.5 * noise(id, 3, count)))
    end
    self.side = dt >= 0.25 and goal or self.side + (goal - self.side) * (1 - exp(-8 * dt))
end

-- Find something to look at. Every third glance returns to the front.
local function glance(self, id, time, face, weight)
    local style = self.style
    local count = latest(id, 4, time, style.look)
    local aside, up = 2 * noise(id, 5, count) - 1, 2 * noise(id, 6, count) - 1
    if noise(id, 7, count) < 0.34 then aside, up = 0.1 * aside, 0 end
    if (face.goal or 0) ~= 0 then aside, up, weight = 0, 0, 0 end
    face.aside, face.above = weight * style.span * aside, weight * (style.level + style.rise * up)
end

-- Choose the next act and the hand or foot that does it, then read its moment.
local function perform(self, id, time)
    local style = self.style
    local count, since = latest(id, 8, time, style.rest)
    local act = Acts[style.acts[1 + math.floor(noise(id, 9, count) * #style.acts)]]
    if act.arm and not self.arms then act = Acts.shoulders end
    local length = act.length
    if act.arm then length = length * (0.8 + 0.4 * noise(id, 10, count)) end
    local hold = self.weight * ease(since / 0.8) * ease((length - since) / 0.8)
    self.act, self.hand, self.hold = act, noise(id, 11, count) < 0.5 and "l" or "r", hold
    local raise, forward, rock, tap, nod = 0, 0, 0, 0, 0
    if act.move and hold > 0 then raise, forward, rock, tap, nod = act.move(since) end
    self.raise, self.forward, self.rock, self.tap, self.nod = hold * raise, hold * forward, hold * rock, hold * tap, hold * nod
end

-- Set the usual foot ahead once the figure relaxes and leave it there. Beds, seats and stairs expect the plain stance.
local function place(self, player, gait)
    local state = player.state
    if self.rise > 0 then
        gait.stance = self.style.stance * (noise(player.id, 13, 0) < 0.5 and -1 or 1)
    elseif state.bed or state.sitting or state.climb or gait.feet[1].tread then
        gait.stance = nil
    end
end

-- Pose the trunk and the hips for this moment. The turn is given in radians per second.
function Idle:update(player, time, turn, face, gait, dt)
    local id = player.id
    relax(self, player, turn, gait, dt)
    balance(self, player, time, dt)
    local style, weight, side = self.style, self.weight, self.side
    glance(self, id, time, face, weight)
    perform(self, id, time)
    self.shift = -side * (1 - weight)
    local lean = weight * side
    self.tilt, self.twist, self.lie = style.tilt * lean, -style.twist * lean, -style.lie * lean
    self.lean, self.chin = weight * style.lean, 0.6 * style.chin * lean
    self.breath = 1 + (style.breath - 1) * weight
    self.rate = 0.88 + 0.24 * noise(id, 12, 0)
    gait.sway = style.sway * lean * gait.scale
    place(self, player, gait)
end

-- Turn the free foot on its ball or its heel. Both keep their contact, and the knee follows.
function Idle:tread(feet)
    if self.weight == 0 then return end
    for _, foot in ipairs(feet) do
        if foot.planted then
            local unloaded = ease(0.5 - 0.8 * foot.sign * self.side)
            foot.pitch = foot.pitch + (self.tap - self.weight * self.style.heel) * unloaded - self.rock
        end
    end
end

local plumb = Rotation.new()

-- Lay the act over a hanging arm. It stays plumb while its shoulder rises.
function Idle:reach(arm, mix)
    if self.weight == 0 then return end
    local act, shown = self.act, arm.shown
    if act.arm and (act.both or act.left or self.hand == arm.name) then
        mix(shown, self.arms[act][arm.name], Hands[act.shape], self.hold)
    end
    if self.raise == 0 and self.forward == 0 then return end
    shown.raise, shown.forward = shown.raise + self.raise, shown.forward + self.forward
    Rotation.multiply(shown[1], Rotation.euler(plumb, 0, -self.forward, -self.raise), shown[1])
end

return Idle
