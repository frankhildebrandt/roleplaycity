local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local parking = require("games.linden.vehicles.parking")
local Clock = require("games.linden.vehicles.clock")
local Drive = require("games.linden.vehicles.drive")
local Impact = require("games.linden.vehicles.dynamics.impact")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local Blinkers = require("games.linden.vehicles.blinkers")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local Riders = require("games.linden.vehicles.riders")
local Seating = require("games.linden.vehicles.seating")
local Dirt = require("games.linden.vehicles.dirt")
local Levels = require("games.linden.levels")
local Route = require("games.linden.klint.expressway.route")
local Access = require("games.linden.vehicles.access")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Shift = require("games.linden.jobs.shift")
local Locks = require("games.linden.vehicles.locks")
local Fleet = {drawDamage = require("games.linden.vehicles.damage").draw}
Fleet.__index = Fleet
local radius, reach = 0.32, 2.5

-- Parked and temporary cars start with the same powertrain and undamaged chassis.
function Fleet:add(id, kind, pose, yaw)
    local car = {
        id = id, kind = kind, model = pose.model or 1, spec = models[kind],
        x = pose.x, z = pose.z, y = pose.y or self.world:height(pose.x, pose.z),
        display = pose.display, station = pose.station,
        yaw = yaw, speed = 0, steer = 0, wheel = 0, roof = 0, crank = 0,
        energy = 1, damage = 0, dents = 0, doors = 0, dirt = 0, gear = 0, rpm = 0, boost = 0, nitro = 1,
        braking = false, signal = 0, off = false, locked = false,
    }
    Tuning.apply(car, Tuning.stock)
    self.list[id] = car
    return car
end

function Fleet.new(world)
    local fleet = setmetatable({world = world, list = {}, loose = {}, ajar = {}}, Fleet)
    for id, spot in ipairs(parking) do
        fleet:add(id, spot.kind or 1, spot, math.rad(spot.yaw))
    end
    return fleet
end

function Fleet:blocked(x, z, radius, feet)
    if not feet and (Route.deck(x,z) or Levels.road(0,x,z)) then feet = self.world:height(x, z) end
    return Collision.pedestrian(self.list, x, z, radius, feet)
end

local function visible(world, car, x, z)
    local y = world:height(x, z)
    if math.abs(y - car.y) > 1 then return false end
    local from = {x = car.x, y = car.y + 1.05, z = car.z}
    local to = {x = x, y = y + 1.2, z = z}
    return world:trace(from, to, 0.1) == 1
end

-- Measure the closest door at the driver's row so a narrow neighbour cannot steal a truck's entry.
local function door(car, player)
    local x, z = Chassis.point(car, 0, car.spec.seatZ)
    local dx, dz = x - player.x, z - player.z
    if dx*dx + dz*dz >= reach*reach then return math.huge end
    local c, s = math.cos(car.yaw), math.sin(car.yaw)
    return (math.abs(dx*c - dz*s) - car.spec.halfWidth)^2 + (dx*s + dz*c)^2
end

function Fleet.sliding(car)
    return car.vx ~= nil and car.vx^2 + car.vz^2 >= 1
end

local function slow(car)
    return math.abs(car.speed) < 1 and not Fleet.sliding(car)
end

-- Nobody but its keeper drives a rented car, nobody outside of the job drives one of its pool, and nobody drives a private
-- car without its key.
local function entitled(car, player)
    return (not car.keeper or car.keeper == player) and Shift.drives(car, player) and (not car.plate or Locks.holds(car, player))
end

-- Which seat a player next to the car gets: the wheel if it is free, otherwise the next door. Nobody boards a car that
-- lies on its side. Without a seat, tell whether the car is "locked" or a door jams.
local function vacancy(car, player)
    if car.tumbling then return end
    if car.locked then return nil, "locked" end
    local own, jams = entitled(car, player) and not player.state.cuffs, false
    if not car.driver and own and door(car, player) < math.huge then
        local entry
        entry, jams = Access.wheel(car, player)
        if entry then return 1, false, entry end
    end
    if own or car.driver then
        local seat, _, stuck = Access.nearest(car, player)
        if seat then return seat, false, Seating.door(car, seat) end
        jams = jams or stuck
    end
    return nil, jams
end

-- Squared metres to the closest door of a car within reach.
local function approach(car, player)
    local range = car.spec.extent + reach
    if (car.x - player.x)^2 + (car.z - player.z)^2 > range * range then return math.huge end
    local _, side = Access.nearest(car, player)
    return math.min(door(car, player), side)
end

-- Return the closest car, the seat it offers, why its door stays shut, and the entrance. An overturned car offers no seat,
-- but anybody can set it up again. Never redirect an interaction with a full car to a different car beside it.
function Fleet:nearest(player)
    local state = player.state
    if state.car or state.sitting or state.bed or state.ragdoll or state.carry or state.activity then return end
    local floor = state.floor or 0
    if floor ~= 0 and not Levels.road(floor, player.x, player.z) then return end
    local view = Levels.view(self.world, floor)
    local nearest, best = nil, reach^2
    for _, car in pairs(self.list) do
        if car.driver == player.id then return end
        local distance = approach(car, player)
        if distance < best and visible(view, car, player.x, player.z) then
            nearest, best = car, distance
        end
    end
    if not nearest or not slow(nearest) then return end
    local seat, jams, entry = vacancy(nearest, player)
    if seat or jams or Tumble.stranded(nearest) then return nearest, seat, jams, entry end
end

local function occupied(world, players, player, x, z)
    if world.occupants and world.occupants:occupied(player, x, z, world:height(x, z), radius) then return true end
    for _, other in pairs(players or {}) do
        if other ~= player and Levels.same(player, other) then
            local spot = other.standing
            if (not world.occupants and (other.x - x)^2 + (other.z - z)^2 < (2*radius)^2)
                or (spot and (spot.x - x)^2 + (spot.z - z)^2 < (2*radius)^2) then return true end
        end
    end
end

-- Whether somebody can stand at a place in the frame of the car.
local function free(fleet, car, player, players, u, v)
    local view = Levels.view(fleet.world, player.state.floor)
    local x, z = Chassis.point(car, u, v)
    if (not view.level or Levels.road(view.level, x, z)) and not fleet:blocked(x, z, radius, view:height(x, z))
        and not view:blocked(x, z, radius) and not occupied(view, players, player, x, z)
        and visible(view, car, x, z) then return x, z end
end

-- Take the best door with room next to it. With all of them blocked, climb out at an end of the car.
local function exit(fleet, car, player, players)
    local spec = car.spec
    for _, way in ipairs(Access.ways(car, player.state.seat or 1)) do
        for _, along in ipairs({0, 1, -1}) do
            local x, z = free(fleet, car, player, players, way.side * (spec.halfWidth + 0.445), way.z + along)
            if x then return x, z, way end
        end
    end
    for v = 1, -1, -2 do
        local x, z = free(fleet, car, player, players, 0, v * (spec.halfLength + 0.46))
        if x then return x, z end
    end
end

-- A car without a driver stands still, unless it still rolls over.
local function park(fleet, car)
    car.steer, car.shift = 0, nil
    car.gear, car.rpm, car.slip, car.suspension = 0, 0, 0, nil
    car.braking, car.signal, car.off = false, 0, false
    car.burning, car.clock = false, nil
    if car.horn == 2 then car.horn = 1 end
    if car.tumbling then fleet.loose[car] = true
    else car.speed, car.vx, car.turn = 0, nil, nil end
end

local function alight(fleet, car, player, x, z)
    local driving = car.driver == player.id
    Riders.leave(car, player)
    if driving then park(fleet, car) end
    player.x, player.z, player.yaw, player.speed = x, z, car.yaw, 0
    player.standing, player.move = nil, nil
    return true
end

local function seat(car, player)
    local place = Seating.place(car, player.state.seat)
    player.x, player.z = Chassis.point(car, place.x, place.z)
    player.yaw, player.speed = car.yaw, 0
    player.state.floor = Route.layer(car.x, car.tumbling and car.base or car.y, car.z)
end

-- Whoever wears cuffs waits for the officer beside the car.
function Fleet:guarded(player)
    local exchange = self.world.exchange
    return player.state.cuffs ~= nil and exchange ~= nil and exchange.police.bonds:guarded(player)
end

-- Somebody on duty puts a cuffed person on the closest free seat, but never at the wheel.
function Fleet:load(car, player)
    local place = Access.nearest(car, player)
    if not place or car.tumbling or not slow(car) then return false end
    player.standing, player.move = {x = player.x, z = player.z, yaw = player.yaw, floor = player.state.floor or 0}, nil
    Access.enter(self, car, player, Seating.door(car, place))
    Riders.board(car, player, place)
    seat(car, player)
    return true
end

-- Only the server chooses a nearby vehicle. No client-supplied ID can claim a seat. Getting in ends a gesture.
function Fleet:use(player, players)
    local state = player.state
    if state.car then
        local car = self.list[state.car]
        if not Riders.aboard(car, player) or not slow(car) or self:guarded(player) then return false end
        local x, z, way = exit(self, car, player, players)
        if not x then return false end
        if way then Access.unlock(self, car, state.seat or 1, way) end
        return alight(self, car, player, x, z)
    end
    local car, place, jams, entry = self:nearest(player)
    if not car or jams then return false end
    if not place then
        car.righting, self.loose[car] = true, true
        return true
    end
    player.standing, player.move = {x = player.x, z = player.z, yaw = player.yaw, floor = state.floor or 0}, nil
    Access.enter(self, car, player, entry)
    state.wave, state.emote = 0, nil
    Riders.board(car, player, place)
    if place == 1 then Locks.take(car, player) end
    seat(car, player)
    return true
end

-- A disconnect must release the seat even at speed or with both doors blocked.
function Fleet:leave(player)
    local car = self.list[player.state.car]
    if not Riders.aboard(car, player) then return false end
    local x, z = exit(self, car, player)
    if not x then player.state.floor = player.standing.floor end
    return alight(self, car, player, x or player.standing.x, z or player.standing.z)
end

-- Everybody gets out before a car disappears.
function Fleet:clear(car)
    for place = 1, #Seating.of(car.spec) do
        local player = car.riders and car.riders[place]
        if player then self:leave(player) end
    end
end

-- Remember a free spot beside the car while it moves, in case the seat has to be released at once.
local function follow(fleet, car, player)
    local spot = player.standing
    if spot.floor ~= player.state.floor or (spot.x - player.x)^2 + (spot.z - player.z)^2 > 3^2
        or fleet:blocked(spot.x, spot.z, radius, car.y) then
        local x, z = exit(fleet, car, player)
        if x then spot.x, spot.z, spot.yaw, spot.floor = x, z, car.yaw, player.state.floor end
    end
end

-- One tick of a person in a car. Only the one at the wheel moves it.
function Fleet:step(player, move, dt)
    local car = self.list[player.state.car]
    if not Riders.aboard(car, player) then return false end
    if car.driver == player.id then
        Riders.weigh(car)
        Drive.step(self, car, move, dt)
        Clock.step(car, player.stamp)
        Dirt.drive(self.world, car, math.abs(car.speed) * dt)
    end
    player.stamp = nil
    seat(car, player)
    follow(self, car, player)
    return true
end

-- Let the cars roll out that somebody has pushed away, and move the doors.
function Fleet:settle(dt)
    Hinges.step(self, dt)
    for car in pairs(self.loose) do
        if car.driver or self.list[car.id] ~= car or not Impact.coast(self, car, dt) then self.loose[car] = nil end
    end
end

function Fleet:pose(player, motion)
    local car = motion.passage and motion.passage.car or self.list[player.state.car]
    local place = car and Seating.place(car, player.state.seat)
    if place then require("games.linden.vehicles.pose")(self, car, motion, place, car.driver == player.id) end
end

function Fleet:draw(renderer, camera, shadow, lod, grime)
    require("games.linden.vehicles.render")(self, renderer, camera, shadow, lod, grime)
end

-- Submit the lamps of all running cars and the light below them once per frame, before any pass is drawn. Whoever avoids
-- flashing light sees indicators that stay on.
function Fleet:lights(renderer, steady)
    self.steady = steady
    self.lit = steady or Blinkers.lit(self.world.environment)
    local Lights = require("games.linden.vehicles.lights")
    local Underglow = require("games.linden.vehicles.custom.underglow")
    local Saloon = require("games.linden.vehicles.saloon")
    local lamps = self.world.environment and self.world.environment.lamps or 0
    local levels = self.meshes and self.meshes.levels or {}
    for _, car in pairs(self.list) do
        if car.driver and not car.off then Lights.road(renderer, self.world, car) end
        local fittings = car.spec.fittings
        if fittings then fittings.glow(renderer, car, steady, 1.5 + 4 * lamps) end
        if levels[car.id] == 0 and Saloon.lit(car, self.world.environment) then Saloon.light(renderer, car) end
        if car.burning then Lights.flame(renderer, car) end
        if lamps > 0 and Underglow.lit(car) then Underglow.light(renderer, car, clock.now(), 9 * lamps) end
    end
end

return Fleet
