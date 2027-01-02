local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Island = require("games.linden.island")
local Lanes = require("games.linden.island.lanes")
local Protocol = require("engine.protocol")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Levels = require("games.linden.levels")
local Seating = require("games.linden.vehicles.seating")
local Route = require("games.linden.klint.expressway.route")
local board = require("tests.klint_buses")
local parked = require("games.linden.klint.parked")
local tordalk = require("games.linden.klint.motors.tordalk")
local stops = {"kai", "kai", "markt", "autohaus", "baudi", "baudi", "krankenhaus", "motel", "kneipe", "posten"}
local klint = {"klintwalze", "klintschlacke", "klintband", "klint"}

-- Use the map arrival, walking around the bookshop's café tables by the kerb.
local function walk(world, car, target)
    local p = Game.spawn(1, "Gast")
    assert(Island.arrive(world, p, Atlas.targets[target], Game.radius, {p}))
    local door = Seating.door(car, 1)
    local x, z = Chassis.point(car, door.x + 0.47*door.side, door.z)
    if target == "autohaus" then
        world:move(p, 0, 6.1-p.z, Game.radius)
        world:move(p, x-p.x, 0, Game.radius)
    elseif car.id == 2 then
        world:move(p, 0, 9.5-p.z, Game.radius)
        world:move(p, x-p.x, 0, Game.radius)
    elseif target == "klintband" or target == "klintschlacke" or target == "klint" then
        world:move(p, 0, z-p.z, Game.radius)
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

-- Each departure uses ordinary key states and a fresh fleet with every other bay occupied.
local function depart(fleet, car, player, ramp)
    local ticks = 0
    local function drive(right, gas)
        ticks = ticks + 1
        local move = Protocol.readMove(Protocol.move(right, gas and -1 or 0, false))
        assert(fleet:step(player, move, 1/60) and car.speed > 0 and ticks < 1200, ("Blocked departure %d at %.2f, %.2f, %.0f degrees, %.1f m/s"):format(car.id, car.x, car.z, math.deg(car.yaw), car.speed))
    end
    -- Turn to a heading at walking pace and straighten the wheel on the way.
    local function turn(degrees)
        local goal = math.rad(degrees)
        repeat
            local left = Chassis.angle(goal - car.yaw)
            drive(math.max(-1, math.min(1, -4 * left)), car.speed < 3.4)
        until math.abs(left) < 0.005 and math.abs(car.steer) < 0.02
    end
    if car.id == 1 then
        turn(-60)
        turn(-90)
        while car.x < 20 do drive(0, true) end
    elseif car.id == 2 then
        turn(140)
        while car.z < 10.3 do drive(0, car.speed < 4.5) end
        turn(90)
        while car.x > -12 do drive(0, true) end
    elseif car.id == 5 or car.id == 6 then
        baudi(car, drive)
    end
    if car.display or car.station or car.id > #fleet.list - #tordalk then
        local x, z = car.x, car.z
        local length = car.spec.halfLength * 2
        while (car.x-x)^2 + (car.z-z)^2 < length^2 do drive(0, true) end
        assert(not fleet:blocked(x,z,Game.radius) and not fleet.world:blocked(x,z,Game.radius))
    elseif ramp then
        local exit = car.yaw-math.pi/2
        local x = car.x-14*math.sin(car.yaw)
        local radius = 2*car.spec.axle/math.tan(0.62) + 0.25
        while math.abs(car.x-x) > radius do drive(0, car.speed < 3.4) end
        turn(math.deg(exit))
        local height = ramp == "klint" and 5.9 or 9
        while car.y < height do drive(0, true) end
        assert(player.state.floor == Route.level and car.speed > 5, ("Ramp left at %.1f m/s on floor %d"):format(car.speed, player.state.floor))
    else
        while Lanes.nearest(car.x, car.z) > -2 do drive(0, true) end
    end
    assert(car.speed > 3 and math.abs(car.steer) < 0.02 and Game.profile.encode(player), ("%d %.2f %.4f"):format(car.id, car.speed, car.steer))
end

-- Cars on lots and in yards stand away from the map arrivals. Step up to the driver's door.
local function step(world, car)
    local p = Game.spawn(1, "Gast")
    local door = Seating.door(car, 1)
    p.x, p.z = Chassis.point(car, door.x + 0.47*door.side, door.z)
    assert(not world:blocked(p.x, p.z, Game.radius) and not world.vehicles:blocked(p.x, p.z, Game.radius))
    if car.station then
        assert(world.vehicles:nearest(p) ~= car, "Anybody takes the ambulance")
        p.rank = {job = {base = car.station}, may = function(_, right) return right == "cars" end}
    end
    assert(world.vehicles:nearest(p) == car, "Door of car " .. car.id)
    return p
end

return function(world)
    local replica = Fleet.new(world)
    local original = #stops + 14
    local fixed = original + #klint
    local buses = fixed + 15
    assert(#replica.list == buses + 1 + #parked + 2 + #tordalk)
    for id = 1, #replica.list do
        local ramp = klint[id-original]
        local target = stops[id] or ramp or "autohaus"
        local fleet = Fleet.new(world)
        world.vehicles = fleet
        local car, copy = fleet.list[id], replica.list[id]
        assert(car.id == id and copy.id == id and car.model == copy.model and car ~= copy)
        assert(car.x == copy.x and car.z == copy.z and car.yaw == copy.yaw)
        assert(not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw), "Obstructed bay " .. id)
        assert(fleet:blocked(car.x, car.z, Game.radius))
        assert(car.display == copy.display)
        local p = id > buses + 1 and step(world, car) or id > fixed and id <= buses and board(world, car)
            or walk(world, car, target)
        assert(fleet:use(p, {p}) and car.driver == p.id and p.state.sitting and p.state.car == id and p.speed == 0)
        assert(Game.profile.encode(p) and fleet:use(p, {p}) and not p.state.car and not p.state.sitting)
        assert(not world:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius))
        assert(fleet:use(p, {p}))
        depart(fleet, car, p, ramp)
        assert(not fleet:use(p, {p}) and car.driver == p.id, "Exit at speed")
        assert(fleet:leave(p) and not car.driver and car.speed == 0 and not p.state.sitting)
        local view = Levels.view(world, p.state.floor)
        assert(not view:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius, view:height(p.x,p.z)))
        if ramp then
            -- A narrow ramp can force an exit behind the car. Walk around it to the driver's door.
            local x, z = Chassis.point(car, -car.spec.halfWidth-Game.radius-0.035, car.spec.seatZ)
            view:move(p, x-p.x, 0, Game.radius)
            view:move(p, 0, z-p.z, Game.radius)
            assert(p.state.floor == Route.level and fleet:nearest(p) == car)
        end
        assert(not p.move and not p.standing and Game.profile.encode(p))
    end
end
