-- Brake lights follow the pedal, indicators the driver. Both reach every client with the pose of the vehicle.
local Fixture = require("tests.economy.fixture")
local Blinkers = require("games.linden.vehicles.blinkers")
local Chassis = require("games.linden.vehicles.chassis")
local Lenses = require("games.linden.vehicles.lenses")
local Zones = require("games.linden.vehicles.damage.zones")
local controls = require("games.linden.controls")
local Drive = require("games.linden.vehicles.drive")
local models = require("games.linden.vehicles.catalog")
local Game = require("games.linden")
local Helm = require("games.linden.replication.helm")
local Pilot = require("games.linden.replication.pilot")
local Range = require("tests.driving_range")
local World = require("engine.world")

local idle, gas, back = {x = 0, z = 0}, {x = 0, z = -1}, {x = 0, z = 1}
local hold = {x = 0, z = 0, run = true}

local function pedal(speed, move, rise, kind)
    local range = Range.new({height = function(_, z) return (rise or 0) * z end})
    local car = Range.car(kind or 1, speed)
    Drive.tick(range, car, move, 1 / 60)
    return car.braking, car
end

local function brakes()
    assert(pedal(12, back) and pedal(-2, gas), "A foot on the brake must show")
    assert(not pedal(12, hold) and not pedal(0, hold), "The handbrake lights the brake lamps")
    assert(pedal(6, hold, 0, 14) and pedal(0, hold, 0, 14), "The only brake of a cycle must show")
    assert(not pedal(12, gas) and not pedal(0, back), "Setting off lights the brake lamps")
    local coasting, car = pedal(12, idle)
    assert(not coasting and car.speed < 12, "Rolling out lights the brake lamps")
    assert(not pedal(12, idle, 0.2) and not pedal(12, idle, -0.2), "A slope lights the brake lamps")
    assert(not pedal(0, idle) and not pedal(0, nil), "A waiting car lights the brake lamps")
    local limited, fast = pedal(75, gas)
    assert(not limited and fast.speed < 75, "The wind lights the brake lamps")
    assert(pedal(12, nil), "A car without input brakes unseen")
end

-- Two clients read the same packets, and the elevation next to the lamps keeps its millimetres. A car that rolls over
-- keeps its lamps.
local function observers()
    local function island()
        local world = World.new(Game.layout)
        Game.prepare(world)
        return world
    end
    local server, first, second = island(), island(), island()
    local sender = Game.replication.sender(server)
    local receivers = {Game.replication.receiver(first), Game.replication.receiver(second)}
    local car, tick = server.vehicles.list[1], 0
    local players = {{id = 1, x = car.x, z = car.z}, {id = 2, x = car.x + 5, z = car.z}}
    sender:step(tick, players, function() end)
    car.driver = 1
    for signal = 0, 3 do
        for _, braking in ipairs({true, false}) do
            tick = tick + 3
            car.signal, car.braking, car.y = signal, braking, signal % 2 == 0 and -3.275 or 67.439
            car.tumbling, car.pitch, car.roll = signal == 3 or nil, 0.4, 1.2
            local rows = {}
            sender:step(tick, players, function(id, data) rows[id] = data end)
            assert(rows[1] and rows[1] == rows[2], "The observers see different lamps")
            for id, world in ipairs({first, second}) do
                assert(receivers[id]:receive(rows[id]))
                receivers[id]:update(1)
                local copy = world.vehicles.list[1]
                assert(copy.signal == signal and copy.braking == braking and math.abs(copy.y - car.y) < 0.0005)
            end
        end
    end
end

-- The forecast moves the driver's own car, but the indicators still come from the server.
local function driver()
    local range = Range.new()
    local car = Range.car(1, 12)
    range.list[1], range.world.vehicles, car.driver, car.clock = car, range, 1, 0
    local pilot, me = Pilot.new(range.world), {id = 1, state = {car = 1}}
    pilot:steer(me, nil, 0, 0, 1, false, false)
    assert(pilot:correct(Helm.write(car, 1)) and pilot:claims(car, {driver = 1, signal = 2}) and car.signal == 2)
    pilot:steer(me, nil, 0.05, 0, 1, false, false)
    assert(car.braking, "The driver sees the brake lamps late")
end

local function switch()
    local f = Fixture.new()
    local fleet, p = f.sim.world.vehicles, f:join(1, "Nora")
    local function take(car)
        p.x, p.z = Chassis.point(car, -car.spec.halfWidth - 0.47, car.spec.seatZ)
        assert(Game.action(f.sim.world, p, f.sim.players, "ride") and p.state.car == car.id)
    end
    f:send(p, "signal 1")
    local car = fleet.list[21]
    take(car)
    assert(car.signal == 0)
    for _, step in ipairs({{1, 1}, {2, 2}, {2, 0}, {3, 3}, {1, 1}, {3, 3}, {3, 0}, {2, 2}}) do
        f:send(p, "signal " .. step[1])
        assert(car.signal == step[2])
    end
    f:send(p, "signal 4")
    assert(car.signal == 2)
    car.braking = true
    assert(fleet:use(p) and car.signal == 0 and not car.braking, "An empty car keeps signalling")
    for _, other in ipairs(fleet.list) do
        if not other.spec.indicators and not other.driver then
            other.driver, p.state.car = p.id, other.id
            f:send(p, "signal 3")
            assert(other.signal == 0, "A bicycle has no indicators")
            other.driver, p.state.car = nil, nil
            break
        end
    end
end

-- Keys 1 to 3 belong to the indicators at the wheel and to the quick slots on foot and beside the driver.
local function keys()
    local original, focused, sent = input, window.focused, {}
    local down = 0
    input = {down = function() return false end, pressed = function(code) return code == down end,
             delta = function() return 0, 0 end, mouse = function() return false end, wheel = function() return 0 end,
             command = function() return false end}
    window.focused = function() return true end
    local camera = require("engine.client.camera").new()
    for choice = 1, 4 do
        down = string.byte("0") + choice
        controls(camera, 1 / 60, function(action) sent[#sent + 1] = action end, {state = {car = 1}})
    end
    down = string.byte("2")
    controls(camera, 1 / 60, function(action) sent[#sent + 1] = action end, {state = {car = 1, seat = 2}}, {keyRevision = 7})
    input, window.focused = original, focused
    assert(table.concat(sent, ",") == "app signal 1,app signal 2,app signal 3,app econ 7 quick 2")
end

local function lamps()
    assert(Blinkers.lit({seconds = 700.1}) and not Blinkers.lit({seconds = 700.5}) and not Blinkers.lit())
    for kind, spec in ipairs(models) do
        assert(spec.tailZ, "Missing tail light")
        assert((spec.indicators ~= nil) == (kind ~= 12 and kind ~= 13),
               spec.name .. " has the wrong indicators")
        for _, lens in ipairs(spec.indicators or {}) do
            assert(#lens == 5 and lens[1] > 0 and lens[1] < spec.halfWidth and math.abs(lens[3]) < spec.halfLength + 0.03,
                   "An indicator floats beside vehicle " .. kind)
        end
    end
    local car = {spec = models[3], speed = 0, braking = true, signal = 3, dents = 6 * Zones.rear}
    local whole = Lenses.read({spec = models[3], speed = 0, signal = 3}, true)
    local dented = Lenses.read(car, false)
    assert(#whole.rear == 2 and whole.signal == 3)
    assert(#dented.rear == 1 and dented.rear[1] == -1 and dented.signal == 0 and dented.key ~= whole.key)
end

brakes()
observers()
driver()
switch()
keys()
lamps()
print("PASS blinkers | pedal, two observers, the driver, switch, keys and lenses")
