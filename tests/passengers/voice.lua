local Chassis = require("games.linden.vehicles.chassis")
local Devices = require("tests.devices")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Session = require("engine.client.session")
local Voice = require("engine.voice")
local f = Fixture.new()
local sim = f.sim
local world, fleet = sim.world, sim.world.vehicles
local driver, phone = f:join(1, "Nora")
local rider = f:join(2, "Emil")
local walker, peer = f:join(3, "Jule")

local function beside(car, p, side)
    p.x, p.z = Chassis.point(car, side*(car.spec.halfWidth+0.445), car.spec.seatZ)
    sim.interest:update(p)
    world.occupants:update(p)
end

local function board(car, p, side)
    beside(car, p, side)
    assert(Game.action(world, p, sim.players, "use") and p.state.car == car.id)
    sim.interest:update(p)
    world.occupants:update(p)
end

local function gain(a, b)
    return Game.voice.gain(world, a, b)
end

local function advance(ticks)
    for _ = 1, ticks do sim:step() end
end

-- Reverse the path as well, including a separate closed cabin and an open two-wheeler.
local car = fleet.list[21]
local nextCar = fleet.list[22]
board(car, driver, -1)
board(car, rider, 1)
board(nextCar, walker, -1)
local sealed = gain(driver, walker)
assert(sealed > 0 and sealed < 0.02 and sealed == gain(walker, driver))
assert(fleet:leave(walker))
beside(car, walker, -1)
local closed = gain(driver, walker)
assert(closed > 0.1 and closed < 0.13 and closed == gain(walker, driver) and gain(driver, rider) == 1)
f:send(rider, "roof")
assert(not car.open)
assert(fleet:window(rider))
advance(32)
local far = gain(driver, walker)
assert(far > closed and far < 0.6)
assert(fleet:window(driver))
advance(16)
local middle = gain(driver, walker)
advance(16)
local near = gain(driver, walker)
assert(middle > far and middle < near)
assert(near > 0.9 and near == gain(walker, driver) and gain(rider, driver) == 1)
assert(fleet:window(driver) and fleet:window(rider))
advance(32)
assert(gain(driver, walker) == closed)
f:send(driver, "roof")
advance(90)
assert(car.open and gain(driver, walker) > closed and gain(driver, walker) < near)
advance(91)
assert(gain(driver, walker) > near)
f:send(driver, "roof")
advance(181)
assert(not car.open and gain(driver, walker) == closed)
assert(fleet:leave(driver) and fleet:leave(rider))
board(fleet.list[17], driver, -1)
beside(fleet.list[17], walker, -1)
assert(gain(driver, walker) == 1 and gain(walker, driver) == 1)
assert(fleet:leave(driver))

-- Use real capture, Opus encoding, server routing, client parsing and playback without sockets or devices.
car = fleet.list[1]
board(car, driver, -1)
board(car, rider, 1)
beside(car, walker, -1)
local devices = Devices.new(42)
local mic, speaker = Voice.new(devices), Voice.new(devices)
local packet
mic:capture(true, function(frame) packet = frame end)
mic:close()
assert(opus.valid(packet) and devices.stats.captured > 0 and devices.stats.opens == devices.stats.closes)
local session = setmetatable({id = walker.id, players = sim.players, inbox = peer}, Session)

local function relay(talker, line)
    local frames = {}
    sim:voice(talker, packet, function(id, data)
        assert(not frames[id])
        frames[id] = data
    end, line)
    return frames
end

local function listen(data)
    local volume
    session:receive(Protocol.voice, data, function(id, level, bytes, key)
        volume = level
        if key then speaker:direct(key, bytes)
        else speaker:receive(sim.players[id], walker, 0, level, bytes) end
    end)
    return volume
end

local room = relay(driver)
assert(room[rider.id]:byte(2) == 255 and listen(room[walker.id]) < 0.13)
assert(relay(walker)[driver.id]:byte(2) == room[walker.id]:byte(2))
assert(fleet:window(driver))
advance(32)
assert(listen(relay(driver)[walker.id]) > 0.9)
assert(fleet:window(driver))
advance(32)

f:send(driver, "offer "..walker.id)
f:send(walker, "agree "..driver.number)
f:send(driver, "call "..walker.number)
local line = assert(phone.call.key)
f:send(walker, "pick "..line)
assert(phone.line == line and peer.line == line)
assert(not next(relay(driver)), "Room frame escaped from an active call")
local direct = relay(driver, line)
assert(not direct[rider.id] and listen(direct[walker.id]) == 1 and speaker:playing(0))
assert(devices.stats.left == devices.stats.right and devices.stats.received == 3)
local reply = relay(walker, line)
assert(reply[driver.id] and not reply[rider.id])
f:send(walker, "hang "..line)
speaker:update(sim.players, session:line())
assert(not speaker:playing(0) and not listen(direct[walker.id]))
assert(not next(relay(driver, line)) and relay(driver)[rider.id])
speaker:close()
print("PASS cabin voice | bidirectional gain, separate cabins, roof, simulated capture, Opus, call isolation")
