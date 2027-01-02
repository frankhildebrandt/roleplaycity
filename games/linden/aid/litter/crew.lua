-- What happens to the stretchers on the server: out of the car and back, push, put down, lie on one and get up again.
local Chassis = require("games.linden.vehicles.chassis")
local Gear = require("games.linden.gear")
local Hold = require("games.linden.aid.litter.hold")
local Levels = require("games.linden.levels")
local Litters = require("games.linden.aid.litter")
local Locks = require("games.linden.vehicles.locks")
local Numbers = require("games.linden.aid.litter.numbers")
local Route = require("games.linden.klint.expressway.route")
local Track = require("games.linden.aid.litter.track")
local Crew = setmetatable({}, {__index = Litters})
Crew.__index = Crew
-- Seconds until a stretcher nobody uses is back in its ambulance, or gone together with a car that no longer exists. A dead
-- body does not use it, so it is put down after the same time.
local patience, orphan = 600, 30
local radius = 0.32

function Crew.new(world)
    return setmetatable({world = world, list = {}, news = {}}, Crew)
end

-- Tell everybody about the new state with the next packet.
local function report(self, litter) self.news[litter.id] = true end

local function enter(self, litter, stage)
    litter.stage, litter.time, litter.idle = stage, 0, 0
    report(self, litter)
end

local function forget(self, litter)
    self.list[litter.id] = nil
    report(self, litter)
end

local function pose(player)
    return {x = player.x, z = player.z, yaw = player.yaw, floor = player.state.floor or 0}
end

-- Both hands on the bar.
local function grab(self, litter, player)
    local state = player.state
    litter.pusher = player
    state.carry, state.weapon, state.aim, player.facing, player.aimed = Numbers.loads + litter.id, nil, nil, nil, nil
    state.wave, state.emote, player.dance, player.turnRate, player.speed = 0, nil, nil, nil, 0
    self.world.props.holds[player] = Hold.new(self, litter, player)
end

local function letgo(self, litter)
    local player = litter.pusher
    if not player then return end
    litter.pusher = nil
    player.state.carry, self.world.props.holds[player] = nil, nil
end

-- Whoever loses the grip leaves the stretcher where it is. On the way in or out it rolls back into the car.
function Crew:release(litter)
    letgo(self, litter)
    if litter.stage == "push" then
        enter(self, litter, "free")
    elseif litter.stage ~= "free" then
        enter(self, litter, "car")
        if not litter.patient then forget(self, litter) end
    end
end

local function unused(self)
    for id = 1, Numbers.most do if not self.list[id] then return id end end
end

local function vacant(self, player, x, z, floor)
    local world = self.world
    local layer = Levels.view(world, floor)
    if layer:blocked(x, z, radius) or not layer.level and world.vehicles:blocked(x, z, radius) then return false end
    return not world.occupants:occupied(player, x, z, layer:height(x, z), radius)
end

-- Pull the stretcher out, with whoever lies on it. Return the reason if that is not possible.
local function unload(self, player, car)
    if car.impound or car.locked and not Locks.holds(car, player) then return "locked" end
    local litter = self:of(car)
    local id = not litter and unused(self)
    if not litter and not id then return "busy" end
    local u, v = Track.behind(car.spec)
    local x, z = Chassis.point(car, u, v)
    local a, b = Chassis.point(car, u, v + Track.lead)
    if not Hold.fits(self.world, litter, player, x, z, car.yaw, 0) or not vacant(self, player, a, b, 0) then return "room" end
    litter = litter or self:add(id, car.id)
    litter.vehicle = car
    litter.from = pose(player)
    grab(self, litter, player)
    enter(self, litter, "out")
end

local function load(self, player, litter)
    local car = self.world.vehicles.list[litter.car]
    if car.locked and not Locks.holds(car, player) then return "locked" end
    litter.from = {x = litter.x, z = litter.z, yaw = litter.yaw, floor = 0, pusher = pose(player)}
    enter(self, litter, "in")
end

local function park(self, _, litter) self:release(litter) end

-- Step behind the feet first, unless a wall or somebody is in the way there.
local function push(self, player, litter)
    if litter.pusher then return "busy" end
    local x, z = Track.grip(litter)
    if (x - player.x)^2 + (z - player.z)^2 > 0.35^2 and not vacant(self, player, x, z, litter.floor) then return "room" end
    player.x, player.z, player.yaw = x, z, litter.yaw
    grab(self, litter, player)
    enter(self, litter, "push")
end

local function wait() return "busy" end

Crew.deeds = {unload = unload, load = load, park = park, push = push, wait = wait}

-- Return whether it worked, and otherwise the reason. Without free hands the notice of every other load is the reason.
function Crew:act(player, deed, target)
    if (deed == "unload" or deed == "push") and Gear.hinders(self.world, player) then return false end
    local reason = Crew.deeds[deed](self, player, target)
    return reason == nil, reason
end

-- Put somebody on a stretcher. They keep a place to get up at, which moves along. Whoever is awake lies there as in a bed.
function Crew:lay(litter, player)
    if litter.patient or litter.stage ~= "free" then return false end
    local state = player.state
    player.standing, player.aboard = pose(player), true
    state.bed, state.lift, player.vertical, player.down, state.impact = litter.bed.id, nil, nil, nil, nil
    state.activity, state.remaining, state.emote, state.wave = nil, nil, nil, 0
    if player.economy.rest == 0 then state.ragdoll = nil end
    litter.patient, litter.idle, player.speed, player.move = player, 0, 0, nil
    self:carry(litter)
    report(self, litter)
    return true
end

function Crew:carry(litter)
    local player = litter.patient
    player.x, player.z, player.yaw = litter.x, litter.z, litter.bed.yaw
    player.state.floor = litter.floor
    self.world.occupants:update(player)
end

-- A free spot beside the stretcher, or behind the open doors of its car.
local function exit(self, litter, player)
    local floor = litter.floor
    if litter.stage == "car" then
        local car = self.world.vehicles.list[litter.car]
        if not car or math.abs(car.speed) > 1 then return end
        for _, u in ipairs({0, 0.7, -0.7}) do
            for _, v in ipairs({0.6, 1.2}) do
                local x, z = Chassis.point(car, u, car.spec.halfLength + v)
                if vacant(self, player, x, z, 0) then return x, z, car.yaw + math.pi, 0 end
            end
        end
        return
    end
    for _, along in ipairs({0, 0.6, -0.6}) do
        for side = 1, -1, -2 do
            local x, z = litter.bed:point(side * 0.72, along)
            if vacant(self, player, x, z, floor) then return x, z, math.atan2(litter.x - x, litter.z - z), floor end
        end
    end
    for side = 1, -1, -2 do
        local x, z = litter.bed:point(0, side * 1.45)
        if vacant(self, player, x, z, floor) then return x, z, math.atan2(litter.x - x, litter.z - z), floor end
    end
end

local function stand(self, litter, player, x, z, yaw, floor)
    player.x, player.z, player.yaw, player.state.floor = x, z, (yaw + math.pi) % (2*math.pi) - math.pi, floor
    player.state.bed, player.standing, player.aboard, litter.patient = nil, nil, nil, nil
    player.speed, player.move = 0, nil
    self.world.occupants:update(player)
    report(self, litter)
    litter.idle = 0
    if litter.stage == "car" then forget(self, litter) end
end

-- Get up. Nobody does that while the stretcher moves or without room beside it. Somebody in cuffs stays in the ambulance
-- as they would on a seat, as long as the police is around.
function Crew:rise(player)
    local litter = self.list[Numbers.lying(player.state)]
    if not litter or litter.stage == "in" or litter.stage == "out" then return false end
    if litter.stage == "car" and self.world.vehicles:guarded(player) then return false end
    local x, z, yaw, floor = exit(self, litter, player)
    if not x then return false end
    stand(self, litter, player, x, z, yaw, floor)
    return true
end

-- Somebody disappears or the stretcher does. There is always a last place where they could stand.
function Crew:discharge(player)
    local litter = self.list[Numbers.lying(player.state)]
    if not litter then return end
    local x, z, yaw, floor = exit(self, litter, player)
    local spot = player.standing
    if not x then x, z, yaw, floor = spot.x, spot.z, spot.yaw, spot.floor end
    stand(self, litter, player, x, z, yaw, floor)
end

-- The one at the bar walks back in front of the stretcher, or up to the doors behind it.
local function walk(self, litter, dt)
    local player, car = litter.pusher, self.world.vehicles.list[litter.car]
    local u = Track.behind(car.spec)
    local v = math.sin(car.yaw) * (litter.x - car.x) + math.cos(car.yaw) * (litter.z - car.z)
    local x, z = Chassis.point(car, u, math.max(v + Track.lead, car.spec.halfLength + 0.5))
    local from = litter.stage == "in" and litter.from.pusher or litter.from
    local t = math.min(1, litter.time / 0.7)
    t = t*t*(3 - 2*t)
    x, z = from.x + (x - from.x)*t, from.z + (z - from.z)*t
    player.speed = math.sqrt((x - player.x)^2 + (z - player.z)^2) / dt
    player.x, player.z = x, z
    player.yaw = Chassis.angle(from.yaw + Chassis.angle(car.yaw - from.yaw)*t)
    self.world.occupants:update(player)
end

-- Where somebody would stand if the game ended now.
local function remember(self, litter, often)
    local player = litter.patient
    if litter.pusher then player.standing = pose(litter.pusher)
    elseif litter.stage == "car" and often then
        local x, z, yaw = exit(self, litter, player)
        if x then player.standing = {x = x, z = z, yaw = Chassis.angle(yaw), floor = 0} end
    end
end

-- A stretcher that stands around without anybody who could still get up from it. Returns whether that has lasted too long.
local function forgotten(litter, dt, limit)
    if litter.stage ~= "free" or litter.patient and not litter.patient.dead then return false end
    litter.idle = (litter.idle or 0) + dt
    return litter.idle > limit
end

local function advance(self, litter, dt, often)
    local car = self.world.vehicles.list[litter.car]
    if car ~= litter.vehicle then car = nil end
    litter.time = litter.time + dt
    if litter.stage ~= "push" and litter.stage ~= "free" then
        if not car then
            -- The car has been taken away around it.
            letgo(self, litter)
            if not litter.patient then return forget(self, litter) end
            return self:discharge(litter.patient)
        end
        if litter.stage == "car" then
            litter.floor = Route.layer(car.x, car.y, car.z)
        else
            if car.speed ~= 0 then return self:release(litter) end
            if litter.time >= Track.seconds then
                if litter.stage == "out" then
                    enter(self, litter, "push")
                    litter.time = Track.seconds
                else return self:release(litter) end
            end
        end
    end
    self:settle(litter, litter.pusher, litter.time)
    if litter.stage == "out" or litter.stage == "in" then walk(self, litter, dt) end
    if litter.patient then
        self:carry(litter)
        remember(self, litter, often)
        if forgotten(litter, dt, patience) then self:rise(litter.patient) end
    elseif forgotten(litter, dt, car and patience or orphan) then
        forget(self, litter)
    end
end

-- Once per tick, after everybody has moved.
function Crew:step(dt)
    self.ticks = (self.ticks or 0) + 1
    for id = 1, Numbers.most do
        local litter = self.list[id]
        if litter then advance(self, litter, dt, self.ticks % 30 == 0) end
    end
end

return Crew
