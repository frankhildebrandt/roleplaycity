local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local parking = require("games.linden.vehicles.parking")
local drive = require("games.linden.vehicles.drive")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local Blinkers = require("games.linden.vehicles.blinkers")
local Dirt = require("games.linden.vehicles.dirt")
local Levels = require("games.linden.levels")
local Route = require("games.linden.klint.expressway.route")
local Fleet = {drawDamage = require("games.linden.vehicles.damage").draw}
Fleet.__index = Fleet
local radius, reach = 0.32, 2.5

-- Parked and temporary cars start with the same powertrain and undamaged chassis.
function Fleet:add(id, kind, pose, yaw)
    local car = {
        id = id, kind = kind, model = pose.model or 1, spec = models[kind],
        x = pose.x, z = pose.z, y = pose.y or self.world:height(pose.x, pose.z),
        display = pose.display,
        yaw = yaw, speed = 0, steer = 0, wheel = 0, roof = 0, crank = 0,
        energy = 1, damage = 0, dents = 0, dirt = 0, gear = 0, rpm = 0, braking = false, signal = 0,
    }
    Tuning.apply(car, Tuning.stock)
    self.list[id] = car
    return car
end

function Fleet.new(world)
    local fleet = setmetatable({world = world, list = {}}, Fleet)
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

-- Never redirect an interaction with an occupied car to a different car beside it.
function Fleet:nearest(player)
    local state = player.state
    if state.car or state.sitting or state.bed or state.ragdoll or state.carry or state.activity then return end
    local floor = state.floor or 0
    if floor ~= 0 and not Levels.road(floor, player.x, player.z) then return end
    local view = Levels.view(self.world, floor)
    local nearest, best = nil, reach^2
    for _, car in pairs(self.list) do
        if car.driver == player.id then return end
        local distance = door(car, player)
        if distance < best and visible(view, car, player.x, player.z) then
            nearest, best = car, distance
        end
    end
    if nearest and not nearest.driver and (not nearest.keeper or nearest.keeper == player) then return nearest end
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

-- Try the driver's door first, then the passenger door and the ends of the vehicle.
local exits = {{-1, 0}, {1, 0}, {-1, 1}, {1, 1}, {-1, -1}, {1, -1}, {0, 1}, {0, -1}}

local function exit(fleet, car, player, players)
    local spec = car.spec
    local view = Levels.view(fleet.world, player.state.floor)
    for _, point in ipairs(exits) do
        local u = point[1] * (spec.halfWidth + 0.445)
        local v = u == 0 and point[2]*(spec.halfLength+0.46) or spec.seatZ + point[2]
        local x, z = Chassis.point(car, u, v)
        if (not view.level or Levels.road(view.level, x, z)) and not fleet:blocked(x, z, radius, view:height(x, z))
            and not view:blocked(x, z, radius) and not occupied(view, players, player, x, z)
            and visible(view, car, x, z) then return x, z end
    end
end

local function park(car, player, x, z)
    car.driver, car.speed, car.steer, car.shift = nil, 0, 0, nil
    car.gear, car.rpm, car.slip, car.suspension = 0, 0, 0, nil
    car.braking, car.signal = false, 0
    player.x, player.z, player.yaw, player.speed = x, z, car.yaw, 0
    player.state.car, player.state.sitting, player.standing, player.move = nil, false, nil, nil
    return true
end

local function seat(car, player)
    player.x, player.z = Chassis.point(car, car.spec.seatX, car.spec.seatZ)
    player.yaw, player.speed = car.yaw, 0
    player.state.floor = Route.layer(car.x, car.y, car.z)
end

-- Only the server chooses a nearby vehicle. No client-supplied ID can claim a seat.
function Fleet:use(player, players)
    local state = player.state
    if state.car then
        local car = self.list[state.car]
        if not car or car.driver ~= player.id or math.abs(car.speed) >= 1 then return false end
        local x, z = exit(self, car, player, players)
        if not x then return false end
        return park(car, player, x, z)
    end
    local car = self:nearest(player)
    if not car then return false end
    local garage = player.economy and player.economy.garage
    Tuning.apply(car, garage and garage[car.kind] or Tuning.stock)
    player.standing = {x = player.x, z = player.z, yaw = player.yaw, floor = state.floor or 0}
    state.car, state.sitting, player.move, car.driver = car.id, true, nil, player.id
    seat(car, player)
    return true
end

-- A disconnect must release the seat even at speed or with both doors blocked.
function Fleet:leave(player)
    local car = self.list[player.state.car]
    if not car or car.driver ~= player.id then return false end
    local x, z = exit(self, car, player)
    if not x then player.state.floor = player.standing.floor end
    return park(car, player, x or player.standing.x, z or player.standing.z)
end

function Fleet:step(player, move, dt)
    local car = self.list[player.state.car]
    if not car or car.driver ~= player.id then return false end
    drive(self, car, move, dt)
    Dirt.drive(self.world, car, math.abs(car.speed) * dt)
    seat(car, player)
    local spot = player.standing
    if spot.floor ~= player.state.floor or (spot.x - player.x)^2 + (spot.z - player.z)^2 > 3^2
        or self:blocked(spot.x, spot.z, radius, car.y) then
        local x, z = exit(self, car, player)
        if x then spot.x, spot.z, spot.yaw, spot.floor = x, z, car.yaw, player.state.floor end
    end
    return true
end

function Fleet:pose(player, motion)
    local car = self.list[player.state.car]
    if car and car.driver == player.id then require("games.linden.vehicles.pose")(self, car, motion) end
end

function Fleet:draw(renderer, camera, shadow, lod, grime)
    require("games.linden.vehicles.render")(self, renderer, camera, shadow, lod, grime)
end

-- Submit the lamps of all occupied cars once per frame, before any pass is drawn. Whoever avoids flashing light sees
-- indicators that stay on.
function Fleet:lights(renderer, steady)
    self.lit = steady or Blinkers.lit(self.world.environment)
    local Lights = require("games.linden.vehicles.lights")
    for _, car in pairs(self.list) do
        if car.driver then Lights.road(renderer, self.world, car) end
    end
end

return Fleet
