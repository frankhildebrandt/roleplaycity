local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local parking = require("games.linden.vehicles.parking")
local drive = require("games.linden.vehicles.drive")
local Fleet = {}
Fleet.__index = Fleet
local radius, reach = 0.32, 2.5

function Fleet.new(world)
    local list = {}
    for id, spot in ipairs(parking) do
        list[id] = {
            id = id, model = spot.model, x = spot.x, z = spot.z, y = world:height(spot.x, spot.z),
            yaw = math.rad(spot.yaw), speed = 0, steer = 0, wheel = 0,
        }
    end
    return setmetatable({world = world, list = list}, Fleet)
end

function Fleet:blocked(x, z, radius)
    return Collision.pedestrian(self.list, x, z, radius)
end

local function visible(world, car, x, z)
    local from = {x = car.x, y = car.y + 1.05, z = car.z}
    local to = {x = x, y = world:height(x, z) + 1.2, z = z}
    return world:trace(from, to, 0.1) == 1
end

-- Never redirect an interaction with an occupied car to a different car beside it.
function Fleet:nearest(player)
    local state = player.state
    if state.car or state.sitting or state.bed or state.ragdoll or state.carry or state.activity
        or (state.floor or 0) ~= 0 then return end
    local nearest, best = nil, reach^2
    for _, car in ipairs(self.list) do
        if car.driver == player.id then return end
        local distance = (car.x - player.x)^2 + (car.z - player.z)^2
        if distance < best and visible(self.world, car, player.x, player.z) then
            nearest, best = car, distance
        end
    end
    if nearest and not nearest.driver then return nearest end
end

local function occupied(world, players, player, x, z)
    if world.occupants and world.occupants:occupied(player, x, z, world:height(x, z), radius) then return true end
    for _, other in pairs(players or {}) do
        if other ~= player and (other.state.floor or 0) == 0 then
            local spot = other.standing
            if (not world.occupants and (other.x - x)^2 + (other.z - z)^2 < (2*radius)^2)
                or (spot and (spot.x - x)^2 + (spot.z - z)^2 < (2*radius)^2) then return true end
        end
    end
end

-- Try the driver's door first, then the passenger door and the ends of the vehicle.
local exits = {{-1.48, 0}, {1.48, 0}, {-1.48, 1}, {1.48, 1}, {-1.48, -1}, {1.48, -1}, {0, 2.5}, {0, -2.5}}

local function exit(fleet, car, player, players)
    for _, point in ipairs(exits) do
        local x, z = Chassis.point(car, point[1], point[2])
        if not fleet:blocked(x, z, radius) and not fleet.world:blocked(x, z, radius)
            and not occupied(fleet.world, players, player, x, z) and visible(fleet.world, car, x, z) then return x, z end
    end
end

local function park(car, player, x, z)
    car.driver, car.speed, car.steer, car.shift = nil, 0, 0, nil
    player.x, player.z, player.yaw, player.speed = x, z, car.yaw, 0
    player.state.car, player.state.sitting, player.standing, player.move = nil, false, nil, nil
    return true
end

local function seat(car, player)
    player.x, player.z = Chassis.point(car, Chassis.seatX, Chassis.seatZ)
    player.yaw, player.speed = car.yaw, 0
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
    player.standing = {x = player.x, z = player.z, yaw = player.yaw}
    state.car, state.sitting, player.move, car.driver = car.id, true, nil, player.id
    seat(car, player)
    return true
end

-- A disconnect must release the seat even at speed or with both doors blocked.
function Fleet:leave(player)
    local car = self.list[player.state.car]
    if not car or car.driver ~= player.id then return false end
    local x, z = exit(self, car, player)
    return park(car, player, x or player.standing.x, z or player.standing.z)
end

function Fleet:step(player, move, dt)
    local car = self.list[player.state.car]
    if not car or car.driver ~= player.id then return false end
    drive(self, car, move, dt)
    seat(car, player)
    local spot = player.standing
    if (spot.x - car.x)^2 + (spot.z - car.z)^2 > 3^2 or self:blocked(spot.x, spot.z, radius) then
        local x, z = exit(self, car, player)
        if x then spot.x, spot.z, spot.yaw = x, z, car.yaw end
    end
    return true
end

function Fleet:pose(player, motion)
    local car = self.list[player.state.car]
    if car and car.driver == player.id then require("games.linden.vehicles.pose")(self, car, motion) end
end

function Fleet:draw(renderer, camera, shadow)
    require("games.linden.vehicles.render")(self, renderer, camera, shadow)
end

-- Submit the headlights of all occupied cars once per frame, before any pass is drawn.
function Fleet:lights(renderer)
    local Lights = require("games.linden.vehicles.lights")
    for _, car in ipairs(self.list) do
        if car.driver then Lights.road(renderer, self.world, car) end
    end
end

return Fleet
