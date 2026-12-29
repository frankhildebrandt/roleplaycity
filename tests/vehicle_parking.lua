local Game = require("games.linden")
local Island = require("games.linden.island")
local Lanes = require("games.linden.island.lanes")
local Protocol = require("engine.protocol")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local stops = {"kai", "kai", "markt", "autohaus", "baudi", "baudi", "krankenhaus", "motel", "kneipe", "posten"}

-- Use the map arrival, walking around the bookshop's café tables by the kerb.
local function walk(world, car, target)
    local p = Game.spawn(1, "Gast")
    assert(Island.travel(world, p, target, Game.radius, {p}))
    local x, z = Chassis.point(car, -car.spec.halfWidth-0.47, car.spec.seatZ)
    if target == "autohaus" then
        world:move(p, 0, 6.1-p.z, Game.radius)
        world:move(p, x-p.x, 0, Game.radius)
    elseif car.id == 2 then
        world:move(p, 0, 9.5-p.z, Game.radius)
        world:move(p, x-p.x, 0, Game.radius)
    end
    world:move(p, x-p.x, z-p.z, Game.radius)
    assert(world.vehicles:nearest(p) == car, "Unreachable from " .. target .. " at " .. car.id .. " from " .. p.x .. "," .. p.z)
    return p
end

-- Drive along the painted aisle and through the signed exit, keeping below 13 km/h on turns.
local function baudi(car, drive)
    local function turn(steer)
        drive(steer, car.speed < 3.4)
    end
    local function yaw()
        return math.deg(car.yaw) % 360
    end
    while math.abs(car.z+13) > 4.4 do turn(0) end
    local side = car.id == 5 and 1 or -1
    while side * (yaw()-90) > 3 do turn(side) end
    while car.x > -263.1 do turn(0) end
    while yaw() < 177 do turn(-1) end
end

-- Each departure uses ordinary key states and a fresh fleet with the other nine bays occupied.
local function depart(fleet, car, player)
    local ticks = 0
    local function drive(right, gas)
        ticks = ticks + 1
        local move = Protocol.readMove(Protocol.move(right, gas and -1 or 0, false))
        assert(fleet:step(player, move, 1/60) and car.speed > 0 and ticks < 1200, "Blocked departure " .. car.id)
    end
    if car.id == 1 then
        for i = 1, 240 do drive(i <= 60 and -1 or (i > 70 and i <= 118 and 1 or 0), true) end
        assert(math.abs(car.yaw+math.pi/2) < 0.04 and car.x > 20)
    elseif car.id == 2 then
        for i = 1, 240 do drive(i <= 143 and 1 or 0, true) end
        assert(math.abs(car.yaw-math.pi/2) < 0.04 and car.x < -12)
    elseif car.id == 5 or car.id == 6 then
        baudi(car, drive)
    end
    while Lanes.nearest(car.x, car.z) > -2 do drive(0, true) end
    assert(car.speed > 5 and car.steer == 0 and Game.profile.encode(player))
end

return function(world)
    local replica = Fleet.new(world)
    assert(#replica.list == #stops + 14)
    for id = 1, #replica.list do
        local target = stops[id] or "autohaus"
        local fleet = Fleet.new(world)
        world.vehicles = fleet
        local car, copy = fleet.list[id], replica.list[id]
        assert(car.id == id and copy.id == id and car.model == copy.model and car ~= copy)
        assert(car.x == copy.x and car.z == copy.z and car.yaw == copy.yaw)
        assert(not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw), "Obstructed bay " .. id)
        assert(fleet:blocked(car.x, car.z, Game.radius))
        local p = walk(world, car, target)
        local _, seat = fleet:nearest(p)
        assert(fleet:use(p, {p}) and p.state.seat == seat and p.state.sitting and p.state.car == id and p.speed == 0)
        if seat == 2 then
            assert(not car.driver and fleet:change(p, 1), "Could not reach the wheel from the kerb")
        end
        assert(car.driver == p.id)
        assert(Game.profile.encode(p) and fleet:use(p, {p}) and not p.state.car and not p.state.sitting)
        assert(not world:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius))
        assert(fleet:use(p, {p}))
        depart(fleet, car, p)
        assert(not fleet:use(p, {p}) and car.driver == p.id, "Exit at speed")
        assert(fleet:leave(p) and not car.driver and car.speed == 0 and not p.state.sitting)
        assert(not world:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius))
        assert(not p.move and not p.standing and Game.profile.encode(p))
    end
end
