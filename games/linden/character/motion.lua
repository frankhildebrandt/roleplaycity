local Climbing = require("games.linden.climbing")
local Footing = require("games.linden.footing")
local Bridal = require("games.linden.character.bridal")
local Coats = require("games.linden.character.coats")
local Dresses = require("games.linden.character.dresses")
local Figure = require("games.linden.character.figure")
local Gait = require("games.linden.character.gait")
local Gesture = require("games.linden.character.gesture")
local Outfit = require("games.linden.character.outfit")
local Armed = require("games.linden.combat.armed")
local Hold = require("games.linden.gear.hold")
local Meal = require("games.linden.consume.motion")
local Handover = require("games.linden.handover.motion")
local Grip = require("games.linden.character.grip")
local Expression = require("games.linden.character.expression")
local Stature = require("games.linden.character.stature")
local Crossing = require("games.linden.character.animation.crossing")
local Idle = require("games.linden.character.animation.idle")
local Leap = require("games.linden.character.animation.leap")
local Performance = require("games.linden.character.animation.performance")
local Pole = require("games.linden.character.animation.pole")
local Root = require("games.linden.character.animation.root")
local Settled = require("games.linden.character.animation.settled")
local Fit = require("games.linden.character.animation.settled.fit")
local sitting = require("games.linden.character.animation.settled.seats")
local Postures = require("games.linden.postures")
local Tempo = require("games.linden.character.animation.tempo")
local Torso = require("games.linden.character.animation.torso")
local Hair = require("games.linden.character.hair_motion")
local Shackled = require("games.linden.police.shackled")
local Stagger = require("games.linden.influence.stagger")
local climb = require("games.linden.walkways.pose")
local standOnTreads = require("games.linden.walkways.treads")
local Litter = require("games.linden.aid.litter.numbers")
local bar = require("games.linden.aid.litter.mesh").handle
local ease = require("games.linden.ease")
local Motion = {eyeHeight = Stature.eyeHeight, hair = Hair.step}
Motion.__index = Motion

local sin, cos, pi = math.sin, math.cos, math.pi
local min, max = math.min, math.max

-- Turn the shoulders just enough for the inner edge of the swinging hand to clear a loose shirt.
local function shirtRoom(body, halfWidth)
    local wrist = body == 1 and 0.185 or 0.176
    return max(0, (halfWidth or 0) - wrist) / 0.45
end

function Motion.new(pose, body, height, collar, sole, look, shirtWidth, shortSkirt)
    local scale = Stature.scale(body, height)
    local gait, drop = Gait.new(pose, sole), Stature.seatDrop(body, scale)
    local skirt = look and Outfit.skirt(look)
    local runRoom, hemRoom = Coats.runRoom(look)
    local folds = skirt == "dress" and Dresses.hemRoom[look.dress] or 0
    local arms = Gesture.new(pose, body, look)
    arms.armed, arms.gear = Armed.new(pose, body), Hold.new(pose, body, look and Figure.belly(look))
    arms.shackled = Shackled.new(pose, body)
    arms.meal = Meal.new(pose, body, arms.gear, arms.keys.arm)
    arms.handover = Handover.new(pose, arms.gear, arms.keys.arm)
    gait.hem = skirt and true
    return setmetatable({
        pose = pose, body = body, collar = collar, gait = gait, face = Expression.new(),
        height = Stature.eyeHeight(body, false, height), scale = scale, drop = drop, frame = {lap = gait:lap(drop)},
        skirt = skirt,
        track = look and Figure.track(look) or 0, standing = {}, sitting = {}, hold = Grip.new(body),
        arms = arms, act = Performance.new(),
        root = Root.new(scale), torso = Torso.new(pose), leap = Leap.new(), idle = Idle.new(pose, body, look), now = {},
        pole = Pole.new(gait, gait.hem), stagger = Stagger.new(), crossing = Crossing.new(shortSkirt),
        covered = shortSkirt, perch = {},
        clearance = look and Figure.clearance(look) + Bridal.clearance(look) or 0,
        runRoom = runRoom, hemRoom = max(hemRoom or 0, folds, shirtRoom(body, shirtWidth)),
        belly = look and Figure.belly(look) or 0,
        roll = 0, rollSpeed = 0, tip = 0, tipSpeed = 0, lift = 0, liftSpeed = 0,
    }, Motion)
end

-- Follow a way into a car or out of it.
local function board(self)
    local x, z, yaw, seated, pace = self.passage:sample()
    self.x, self.z, self.yaw, self.seated, self.seat = x, z, yaw, seated, seated
    self.eyeY = self.height + (self.gait.gain * (1 - seated) - self.drop * seated) * self.scale
    return seated, pace
end

-- Interpolate only the visible skeleton. The server and collision system retain the actual seat.
function Motion:place(player, dt)
    local seated = player.state.sitting
    local current = seated and self.sitting or self.standing
    current.x, current.z, current.yaw = player.x, player.z, player.yaw
    if self.passage then return board(self) end
    local target = seated and 1 or 0
    self.seat = min(1, max(0, (self.seat or target) + (2 * target - 1) * dt / 0.41))
    local blend = ease(self.seat)
    self.seated = blend
    self.eyeY = self.height + (self.gait.gain * (1 - blend) - self.drop * blend) * self.scale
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

-- Describe the moment every layer of the pose shares. A hand at the face holds the gaze still.
local function describe(self, time, player, seated)
    local frame, free, beat = self.frame, 1 - self.act.still, time + player.id * 1.91
    local idle, pant = self.idle, beat * 1.76 * self.idle.rate
    frame.beat, frame.idle, frame.breath = beat, idle, idle.breath * (sin(pant) + 0.18 * sin(2 * pant))
    frame.phase, frame.seated, frame.body = 2 * pi * self.gait.phase, seated, 1 - seated
    frame.course = self.gait.course
    frame.clearance = self.clearance + max(self.hemRoom, self.runRoom * min(1, self.now.elbow)) * frame.body
    frame.belly, frame.skirt, frame.crossed = self.belly, self.skirt, self.gait.crossed
    frame.dancing = self.gait.dancing
    frame.lapRest = seated > 0 and not player.state.car and not player.state.activity and self.lapRest
    frame.air, frame.sink = self.leap.air, self.leap.sink
    frame.lead = self.torso.lead * frame.body * free * (1 - self.hold.ear) * (1 - 0.65 * self.act.load)
    frame.brace = min(1, math.abs(frame.lead) * 3.2) * min(1, self.torso.approach / 5.8)
    frame.gaze, frame.elevation = self.face.yaw * free + frame.lead, self.face.pitch * free
    return frame, (1 - self.hold.ear) * free
end

-- Measure a carried object across the chest, as an ellipse so that a turned corner does not push the hands apart.
local function breadth(player, world, scale)
    if Litter.pushing(player.state) then return 2 * bar.x / scale end
    local body = player.state.carry and world and world.dynamic and world.dynamic.list[player.state.carry]
    if not body then return end
    local turn = 2 * math.atan2(body.qy, body.qw) - player.yaw
    return math.sqrt((body.w * cos(turn))^2 + (body.d * sin(turn))^2) / scale
end

-- How high the soles are above whatever carries them. Nobody flies on a ladder or while climbing.
local function airborne(player, world)
    local state = player.state
    local lift = player.lift or state.lift or 0
    if lift == 0 or state.climb or state.activity == Climbing.activity then return 0 end
    if not world then return lift end
    local floor = world:height(player.x, player.z)
    local top = Footing.top(world, player.x, player.z, 0.32, floor + lift + 0.05)
    return max(0, lift - max(0, (top or floor) - floor))
end

-- Move the root with the hips, in metres of an unscaled body to the right, up and back.
function Motion:shift(x, y, z)
    local scale, c, s = self.scale, cos(self.yaw), sin(self.yaw)
    self.x, self.z = self.x + (x * c + z * s) * scale, self.z + (z * c - x * s) * scale
    self.offset = self.offset + y * scale
end

-- Change the way of sitting on top of the ordinary one. Without a choice this costs nothing.
function Motion:settle(player, world, dt)
    local id = self.seated == 1 and Postures.choose(self.perch, world, player, self.skirt) or nil
    if not id and not self.settled then return end
    self.settled = self.settled or Settled.new(self, sitting, Fit.seat, 1.35, 0.45)
    if not self.settled:update(id, dt, self, self.perch.support, self.seated == 1) then return end
    self:shift(self.settled:apply(self.offset / self.scale))
    self.hold.rise = self.settled:bend()
    return self.settled
end

-- Note how far the hips have left the place of the body, to the right and ahead in metres. The camera stays there.
function Motion:stray(right, ahead)
    local c, s = cos(self.yaw), sin(self.yaw)
    self.strayX, self.strayZ = self.strayX + right * c - ahead * s, self.strayZ - right * s - ahead * c
end

-- Look out of the displayed eyes in first person while the root stays at the hips. The weight tells how far the head has
-- left its usual place above the body.
function Motion:look(weight)
    local pose, scale = self.pose, self.scale
    local ax, ay, az = pose:point("eye_l", pose:pivot("eye_l"))
    local bx, by, bz = pose:point("eye_r", pose:pivot("eye_r"))
    local c, s = cos(self.yaw), sin(self.yaw)
    local x, z, rest = (ax + bx) * scale / 2, (az + bz) * scale / 2, 1 - weight
    self.eyeX = self.x + (x*c + z*s) * weight - self.strayX * rest
    self.eyeZ = self.z + (z*c - x*s) * weight - self.strayZ * rest
    self.eyeY = self.eyeY + (self.offset + (ay + by) * scale / 2 - self.eyeY) * weight
end

local function around(angle)
    return (angle + pi) % (2 * pi) - pi
end

-- A full turn of a dance belongs to the visible figure only. At an edge the feet stay on their prints, and whoever
-- walks across the floor faces the way again.
function Motion:pirouette()
    local dancing, still = self.gait.dancing, 1 - self.gait.roamed
    local turned = self.turned or 0
    local free = turned ~= 0
    if dancing then free = not dancing.edge end
    local goal = free and self.act.spin or 0
    turned = turned + around(goal - turned)
    if still > 0.9999 or still < 0.0001 then turned = around(turned) end
    local spin = turned * still
    self.whirl = around(spin - (self.spin or 0))
    self.spin, self.turned = spin, turned
    return spin
end

-- Update once before rendering. Snaps between seats do not add walking distance, and a body that is moved without
-- speed of its own takes its feet along. Loads and interactions are fitted to the neutral posture, so they suspend
-- the style.
function Motion:apply(player, time, actors, world)
    local dt = self.time and time - self.time or 1
    if self.ladder ~= player.state.climb then self.ladder, self.grip, dt = player.state.climb, nil, 1 end
    if dt <= 0 or dt > 0.25 then dt = 1 end
    local state, distance, seated, pace = player.state, player.distance or 0, self:place(player, dt)
    local pose, gait, act, face, now, torso = self.pose, self.gait, self.act, self.face, self.now, self.torso
    local speed, scale, stagger = (pace or player.speed) * (1 - seated), self.scale, self.stagger
    stagger:update(player, dt)
    self.strayX, self.strayZ = stagger.x, stagger.z
    self.x, self.z = self.x + stagger.x, self.z + stagger.z
    self.yaw = self.yaw + self:pirouette()
    self.leap:update(airborne(player, world), dt)
    local walking = speed > 0 and self.leap.height < 0.03
    local travel = walking and (pace and pace * dt or max(0, distance - (self.distance or 0))) or 0
    self.time, self.distance = time, distance
    self.root:follow(self.x, self.z, self.yaw, travel, world, dt, self.leap.air)
    self.idle:update(player, time, player.turn or self.root.shift.turn / dt, face, gait, world and dt or 1)
    stagger:sway(self.idle, gait, time, player.id)
    local busy = state.carry or (state.remaining or 0) > 0
    Tempo.update(now, speed / math.sqrt(scale * gait.scale), busy and "steady" or state.walk, dt, self.track, self.skirt,
                 gait.arch, stagger.weight > 0 and stagger.kind.walk, stagger.weight)
    act:update(state, self.carry, breadth(player, world, scale), dt, 1 - 0.55 * max(seated, min(1, speed / 2)), player)
    self.arms.armed:update(state, dt)
    self.arms.gear:update(state, self.arms.armed.amount > 0 or self.pole.share > 0, dt)
    self.arms.gear:climb(self.root, dt)
    self.arms.meal:update(state, dt)
    self.arms.handover:update(state, dt)
    act.still = max(act.still, self.arms.meal.still, self.arms.handover.near)
    self.arms.shackled:update(state, dt)
    self.hold:update(not state.climb and not state.depth and state.device, dt)
    self.blink, self.jaw, self.smile, self.brow = face:apply(pose, player, time, dt, act, actors, world)
    self.jaw = max(self.jaw, self.arms.meal.jaw)
    torso:balance(speed, self.root.shift.turn, dt)
    gait:walk(now, speed, self.root, world, seated, dt, act, (self.root.shift.turn - self.whirl) / dt)
    if seated == 0 and not gait.dancing and not gait.ledge then self.idle:tread(gait.feet) end
    gait.crossed = self.crossing:update(player, world, scale, seated, dt)
    local frame, ease = describe(self, time, player, seated)
    torso:hips(now, frame, gait, act)
    self.offset = standOnTreads(gait, now, self.leap, seated, self.drop, dt) * scale
    self:shift(gait.side, 0, -gait.ahead)
    self.sway = gait.sway * scale
    self:stray(self.sway, gait.ahead * scale)
    torso:apply(now, frame, face, act, ease)
    self.eyeX, self.eyeZ, frame.settled = nil, nil, self:settle(player, world, dt)
    self.arms.meal:nod()
    self.arms.handover:lean(player, actors, world, self)
    self.arms:apply(now, frame, act, self.hold)
    self.arms.armed:bend(self)
    if state.climb then climb(self, player, dt) end
    local bent = max(frame.settled and frame.settled.weight or 0, self.arms.handover.near)
    if bent > 0 then self:look(bent) end
    self.pole:apply(self, player, dt)
    self:hair(self.yaw + face.yaw + frame.lead, dt, frame.phase)
end

-- Sink onto bent knees with both soles in place. Lengths are in metres for a leg of 0.88 m.
function Motion:crouch(drop, back)
    local gait = self.gait
    local size = gait.scale * self.scale
    gait:crouch(drop, back)
    self.offset, self.eyeY = gait.offset * self.scale, self.eyeY - drop * size
    self.x, self.z = self.x + sin(self.yaw) * back * size, self.z + cos(self.yaw) * back * size
end

-- Find the middle between both palms in the world, where a carried object belongs.
function Motion:grasp()
    local pose, scale = self.pose, self.scale
    local ax, ay, az = pose:point("middle_01_l", pose:pivot("middle_01_l"))
    local bx, by, bz = pose:point("middle_01_r", pose:pivot("middle_01_r"))
    local x, z, c, s = (ax + bx) / 2 * scale, (az + bz) / 2 * scale, cos(self.yaw), sin(self.yaw)
    return self.x + x*c + z*s, (self.ground or 0) + self.offset + (ay + by) / 2 * scale, self.z + z*c - x*s, self.yaw
end

return Motion
