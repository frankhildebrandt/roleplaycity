local Protocol = require("engine.protocol")
local Chassis = require("games.linden.vehicles.chassis")
local Clock = require("games.linden.vehicles.clock")
local Drive = require("games.linden.vehicles.drive")
local Helm = require("games.linden.replication.helm")
local Rotation = require("games.linden.character.animation.rotation")
local Ride = require("games.linden.vehicles.ride")
local tick, settle, tear = 1 / 60, 7, 6
local Pilot = {}
Pilot.__index = Pilot

-- The driver sees the own car react at once. A ghost follows the same rules as the server's car, a few ticks ahead of
-- it. Whenever the server reports the true state, the ghost starts there and repeats the inputs given since.
function Pilot.new(world)
    return setmetatable({world = world, stamp = 0, time = 0}, Pilot)
end

local static = {"id", "kind", "model", "spec", "code", "fit", "energy", "damage", "dents", "roof", "load", "off"}

local function board(self, car)
    self.car, self.ghost, self.tick, self.inputs = car, nil, nil, {}
    self.time, self.x, self.y, self.z, self.yaw = 0, 0, 0, 0, 0
    self.fleet = {world = self.world, list = self.world.vehicles.list, loose = {}, foretold = true}
end

local function remember(ghost)
    ghost.lastX, ghost.lastY, ghost.lastZ, ghost.lastYaw = ghost.x, ghost.y, ghost.z, ghost.yaw
    ghost.lastPitch, ghost.lastRoll = ghost.pitch or 0, ghost.roll or 0
end

local function advance(self, input)
    local ghost = self.ghost
    remember(ghost)
    Drive.tick(self.fleet, ghost, input, tick)
end

-- Take the server's state and repeat what the driver has done since. The jump this causes fades out on the screen,
-- unless it is a journey.
function Pilot:correct(data)
    local at, state = Helm.read(data)
    local car = self.car
    if not at or not car or state.id ~= car.id or self.tick and at <= self.tick then return false end
    self.tick = at
    local old, ghost = self.ghost, self.ghost or {wheel = car.wheel, crank = car.crank or 0}
    local x, y, z, yaw = ghost.x, ghost.y, ghost.z, ghost.yaw
    for _, key in ipairs(static) do ghost[key] = car[key] end
    ghost.vx, ghost.vz, ghost.turn, ghost.shift, ghost.tumbling = nil, nil, nil, nil, nil
    for key, value in pairs(state) do ghost[key] = value end
    remember(ghost)
    self.ghost = ghost
    local wheel, crank = ghost.wheel, ghost.crank
    for i = Clock.ahead(state.clock, self.stamp) - 1, 0, -1 do advance(self, self.inputs[(self.stamp - i) % 256]) end
    ghost.wheel, ghost.crank = wheel, crank
    if old then
        self.x, self.y, self.z = self.x + x - ghost.x, self.y + y - ghost.y, self.z + z - ghost.z
        self.yaw = Chassis.angle(self.yaw + yaw - ghost.yaw)
    end
    if self.x^2 + self.y^2 + self.z^2 > tear^2 then self.x, self.y, self.z, self.yaw = 0, 0, 0, 0 end
    return true
end

local shown = {"speed", "steer", "gear", "rpm", "turn", "vx", "vz", "spin", "boost", "nitro", "burning", "unleashed",
               "tumbling", "pitch", "roll", "braking"}

local from, to = Rotation.new(), Rotation.new()

-- A car that rolls over its nose turns its heading around at once, so its orientation blends as a whole.
local function tumble(car, ghost, t)
    Rotation.euler(from, ghost.lastPitch, ghost.lastYaw, ghost.lastRoll)
    Rotation.mix(from, Rotation.euler(to, ghost.pitch, ghost.yaw, ghost.roll), t)
    car.pitch, car.yaw, car.roll = Rotation.angles(from)
end

-- Show the ghost between its last two ticks, plus what is left of the latest correction.
local function display(self, dt)
    local car, ghost, t = self.car, self.ghost, self.time / tick
    local fade = math.exp(-settle * dt)
    self.x, self.y, self.z, self.yaw = self.x * fade, self.y * fade, self.z * fade, self.yaw * fade
    car.x = ghost.lastX + (ghost.x - ghost.lastX) * t + self.x
    car.y = ghost.lastY + (ghost.y - ghost.lastY) * t + self.y
    car.z = ghost.lastZ + (ghost.z - ghost.lastZ) * t + self.z
    car.yaw = Chassis.angle(ghost.lastYaw + Chassis.angle(ghost.yaw - ghost.lastYaw) * t + self.yaw)
    car.wheel = ghost.wheel
    if car.spec.crank then car.crank = ghost.crank end
    for _, key in ipairs(shown) do car[key] = ghost[key] end
    if ghost.tumbling then tumble(car, ghost, t) end
    car.thud, ghost.thud = ghost.thud or car.thud, nil
    Ride.follow(self.world, car, dt)
end

local function release(self)
    local car = self.car
    if car then car.vx, car.vz, car.turn, car.spin, car.burning = nil, nil, nil, nil, false end
    self.car, self.ghost = nil, nil
end

-- Call once per frame with the raw controls. The person at the wheel goes where the car goes.
function Pilot:steer(me, actor, dt, x, z, run, control)
    local car = me and me.state and me.state.car and self.world.vehicles.list[me.state.car]
    if not car or car.driver ~= me.id then return release(self) end
    if self.car ~= car then board(self, car) end
    local input = Protocol.readMove(Protocol.move(x, z, run, control))
    self.time = self.time + dt
    while self.time >= tick do
        self.time, self.stamp = self.time - tick, (self.stamp + 1) % 256
        self.inputs[self.stamp] = input
        if self.ghost then advance(self, input) end
    end
    if self.ghost then
        display(self, dt)
        if actor then actor.x, actor.z, actor.yaw = car.x, car.z, car.yaw end
    end
    return self.stamp
end

-- Hold back the common motion of the own car for as long as the forecast shows it. Only the server knows the
-- indicators, the ignition and the lock.
function Pilot:claims(car, target)
    if self.car ~= car or not self.ghost then return false end
    if target.driver == car.driver then
        car.signal, car.off, car.locked = target.signal, target.off, target.locked
        return true
    end
    release(self)
    return false
end

return Pilot
