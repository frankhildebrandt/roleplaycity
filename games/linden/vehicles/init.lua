local Access = require("games.linden.vehicles.access")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local parking = require("games.linden.vehicles.parking")
local drive = require("games.linden.vehicles.drive")
local models = require("games.linden.vehicles.catalog")
local Tuning = require("games.linden.vehicles.tuning")
local Windows = require("games.linden.vehicles.windows")
local Fleet = {nearest = Access.nearest, window = Windows.toggle, updateWindows = Windows.update}
Fleet.__index = Fleet

function Fleet.new(world)
    local list = {}
    for id, spot in ipairs(parking) do
        list[id] = {
            id = id, model = spot.model or 1, kind = spot.kind or 1, spec = models[spot.kind or 1],
            x = spot.x, z = spot.z, y = world:height(spot.x, spot.z), roof = 0, crank = 0,
            yaw = math.rad(spot.yaw), speed = 0, steer = 0, wheel = 0, windows = 0, riders = {},
        }
        Tuning.apply(list[id], Tuning.stock)
    end
    return setmetatable({world = world, list = list, aboard = {}, panes = {}, roofs = {}}, Fleet)
end

function Fleet:blocked(x, z, radius)
    return Collision.pedestrian(self.list, x, z, radius)
end

-- Check the actual session as well as its slot, which can be reused after a disconnect.
function Fleet:riding(player)
    local car = self.aboard[player.id]
    local state = player.state
    if car and car.id == state.car and car.riders[state.seat] == player and state.sitting then return car end
end

local function position(car, player)
    local seat = car.spec.seats[player.state.seat]
    player.x, player.z = Chassis.point(car, seat.x, seat.z)
    player.yaw, player.speed = car.yaw, 0
end

local function release(car, index)
    car.riders[index] = nil
    if index == 1 then
        car.driver, car.speed, car.steer, car.shift = nil, 0, 0, nil
    end
end

-- Only a new driver brings their garage. A passenger never resets a running vehicle.
local function board(car, player, index, entrance)
    if index == 1 then
        local garage = player.economy and player.economy.garage
        Tuning.apply(car, garage and garage[car.kind] or Tuning.stock)
        car.driver = player.id
    end
    car.riders[index], player.move, player.turnRate = player, nil, nil
    player.standing.door = not car.spec.saloon and entrance or car.spec.seats[index].door
    local state = player.state
    state.car, state.seat, state.sitting = car.id, index, true
    state.wave, state.emote = 0, nil
    position(car, player)
end

-- Validate the destination before freeing the current seat. Never displace another rider.
function Fleet:change(player, index)
    local car = self:riding(player)
    if not car or car.speed ~= 0 then return false end
    local current, seats = player.state.seat, car.spec.seats
    if not index then
        for offset = 1, #seats-1 do
            local nextSeat = (current-1+offset) % #seats + 1
            if Access.available(self.world, car, nextSeat, player) then index = nextSeat break end
        end
    end
    if not Access.available(self.world, car, index, player) then return false end
    release(car, current)
    board(car, player, index)
    return true
end

-- A disconnect, collapse or journey must release even a moving or boxed-in vehicle.
function Fleet:leave(player, voluntary, players)
    local car = self:riding(player)
    if not car or voluntary and math.abs(car.speed) >= 1 then return false end
    local x, z = Access.exit(self, car, player, players)
    if voluntary and not x then return false end
    release(car, player.state.seat)
    self.aboard[player.id] = nil
    player.x, player.z = x or player.standing.x, z or player.standing.z
    player.yaw, player.speed, player.standing, player.move = car.yaw, 0, nil, nil
    player.state.car, player.state.seat, player.state.sitting = nil, nil, false
    return true
end

function Fleet:use(player, players)
    if player.state.car then return self:leave(player, true, players) end
    local car, index, entrance = self:nearest(player)
    if not car then return false end
    self.aboard[player.id] = car
    player.standing = {x = player.x, z = player.z, yaw = player.yaw}
    board(car, player, index, entrance)
    return true
end

-- Save a recent, walkable return point for profiles even when a bus is carrying a full load.
local function remember(fleet, car)
    if car.savedX and (car.savedX-car.x)^2 + (car.savedZ-car.z)^2 < 2^2 then return end
    car.savedX, car.savedZ = car.x, car.z
    local stops = {}
    for _, rider in pairs(car.riders) do
        local door = rider.standing.door
        if not stops[door] then
            local x, z = Access.exit(fleet, car, rider)
            stops[door] = {x = x, z = z}
        end
        local spot, stop = rider.standing, stops[door]
        if stop.x and not (fleet.world.restricted and fleet.world.restricted(rider, stop.x, stop.z)) then
            spot.x, spot.z, spot.yaw = stop.x, stop.z, car.yaw
        end
    end
end

-- Move everyone in the driver's tick, independent of player iteration order.
function Fleet:step(player, move, dt)
    local car = self:riding(player)
    if not car then return false end
    if player.state.seat ~= 1 or car.driver ~= player.id then return true end
    drive(self, car, move, dt)
    for _, rider in pairs(car.riders) do position(car, rider) end
    remember(self, car)
    return true
end

function Fleet:pose(player, motion)
    local car = self.list[player.state.car]
    if car then require("games.linden.vehicles.pose")(self, car, motion, player.state.seat or 1) end
end

function Fleet:draw(renderer, camera, shadow, lod)
    require("games.linden.vehicles.render")(self, renderer, camera, shadow, lod)
end

-- Submit the headlights of all driven cars once per frame, before any pass is drawn.
function Fleet:lights(renderer)
    local Lights = require("games.linden.vehicles.lights")
    for _, car in ipairs(self.list) do
        if car.driver then Lights.road(renderer, self.world, car) end
    end
end

return Fleet
