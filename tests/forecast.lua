local Protocol = require("engine.protocol")
local World = require("engine.world")
local Chassis = require("games.linden.vehicles.chassis")
local Clock = require("games.linden.vehicles.clock")
local Fleet = require("games.linden.vehicles")
local Helm = require("games.linden.replication.helm")
local Look = require("games.linden.character.look")
local Riders = require("games.linden.vehicles.riders")
local Pilot = require("games.linden.replication.pilot")
local tick = 1 / 60

local function plain()
    local world = World.new({size = 48, extent = 200, generate = function() end})
    world.vehicles = Fleet.new(world)
    for id, car in ipairs(world.vehicles.list) do car.x, car.z, car.y = id * 9, 9000, 0 end
    return world
end

-- The keys of a chase: launch, sweeping bends, a handbrake turn, nitrous oxide and a hard stop.
local function keys(i)
    local second = i / 60
    if second < 4 then return 0, -1, false, false end
    if second < 6 then return second % 1 < 0.5 and 1 or -1, -1, false, true end
    if second < 6.7 then return 1, 0, true, false end
    if second < 11 then return math.sin(second * 2) > 0.3 and 1 or 0, -1, false, false end
    return 0, 1, false, false
end

-- Run server and driver at different frame rates over a line with delay, jitter and loss. Measure the corrections and
-- the jerks between two frames of the driver.
local function chase(kind, delay, jitter, loss, frame)
    local server, client = plain(), plain()
    local car, copy = server.vehicles.list[1], client.vehicles.list[1]
    local player = {id = 1, state = {look = Look.encode(Look.neutral())}, standing = {x = 0, z = 0, floor = 0, yaw = 0}}
    for _, c in ipairs({car, copy}) do
        c.kind, c.spec = kind, require("games.linden.vehicles.catalog")[kind]
        c.x, c.z, c.y, c.yaw = 0, 0, 0, 0
        Riders.board(c, player, 1)
    end
    math.randomseed(7)
    local pilot, up, down, now, at = Pilot.new(client), {}, {}, 0, 0
    local worst, jerk, top, last = 0, 0, 0, nil
    local function post(queue, message)
        if math.random() < loss then return end
        queue[#queue+1] = {due = now + delay + math.random() * jitter, message = message}
    end
    local function collect(queue, receive)
        for i = #queue, 1, -1 do
            if queue[i].due <= now then receive(table.remove(queue, i).message) end
        end
    end
    while now < 13 do
        now = now + frame
        collect(down, function(data) pilot:correct(data) end)
        local x, z, run, control = keys(math.floor(now * 60))
        local stamp = pilot:steer(player, nil, frame, x, z, run, control)
        post(up, {Protocol.move(x, z, run, control), stamp})
        while at * tick <= now do
            at = at + 1
            collect(up, function(message) player.move, player.stamp = Protocol.readMove(message[1]), message[2] end)
            assert(server.vehicles:step(player, player.move, tick))
            if at % 3 == 0 and car.clock then post(down, Helm.write(car, at)) end
        end
        if pilot.ghost and now > 1 then
            top = math.max(top, car.speed)
            local speed = math.sqrt((car.vx or 0)^2 + (car.vz or 0)^2)
            if last then
                local step = math.sqrt((copy.x-last.x)^2 + (copy.z-last.z)^2)
                jerk = math.max(jerk, math.abs(step - last.step) / frame)
                last.step = step
            else last = {step = speed * frame} end
            last.x, last.z = copy.x, copy.z
            worst = math.max(worst, math.sqrt(pilot.x^2 + pilot.z^2))
        end
    end
    for _ = 1, 300 do
        now = now + tick
        collect(down, function(data) pilot:correct(data) end)
        pilot:steer(player, nil, tick, 0, 0, false, false)
        server.vehicles:step(player, nil, tick)
        at = at + 1
        if at % 3 == 0 then post(down, Helm.write(car, at)) end
    end
    assert(car.speed == 0 and copy.speed == 0, "Both ends come to rest")
    assert(math.abs(copy.x-car.x) < 0.05 and math.abs(copy.z-car.z) < 0.05, "Rest at the same place")
    return worst, jerk, top
end

-- The complete state survives the wire.
local function wire()
    local world = plain()
    local car = world.vehicles.list[1]
    car.vx, car.vz, car.turn, car.push, car.pull, car.spin = 61.25, -48.5, -2.1, 9.3, -11.2, 4.4
    car.clock, car.nitro, car.boost, car.burning, car.gear, car.rpm = 250, 0.41, 0.7, true, -1, 6500
    car.speed, car.steer, car.shift, car.y = 77.7, -0.6, 0.13, -3.275
    local data = Helm.write(car, 123456789)
    assert(#data < 80)
    local at, state = Helm.read(data)
    assert(at == 123456789 and state.id == car.id and state.clock == 250 and state.burning and not state.unleashed)
    for _, key in ipairs({"x", "y", "z", "yaw", "vx", "vz", "turn", "push", "pull", "spin", "steer", "speed", "gear",
                          "rpm", "shift", "boost", "nitro"}) do
        assert(math.abs(state[key] - car[key]) < 0.0021, key)
    end
    assert(not Helm.read(data .. "x") and not Helm.read(data:sub(1, -2)))
    car.vx = nil
    local _, cycle = Helm.read(Helm.write(car, 1))
    assert(not cycle.vx and not cycle.turn)
end

-- The count follows a lasting shift by single ticks and starts over after a long gap.
local function count()
    local car = {}
    Clock.step(car, 11)
    assert(car.clock == 11 and Clock.ahead(car.clock, 20) == 9 and Clock.ahead(250, 4) == 10 and Clock.ahead(9, 4) == 0)
    Clock.step(car)
    assert(car.clock == 12)
    for i = 1, 200 do Clock.step(car, (12 + i + 2) % 256) end
    assert(math.abs((12 + 200 + 2) % 256 - car.clock) <= 1)
    Clock.step(car, 100)
    assert(car.clock == 100)
end

wire()
count()
for _, case in ipairs({{10, 0, 0, 0, tick}, {1, 0.03, 0.01, 0.02, tick}, {5, 0.06, 0.02, 0.05, 1/75}, {15, 0.04, 0.01, 0.02, 1/144}}) do
    local worst, jerk, top = chase(unpack(case))
    print(("Forecast | model %d, %d ms and %d ms jitter each way, %d %% loss, %.0f Hz: largest correction %.2f m, largest change of pace %.1f m/s, top speed %.0f m/s")
        :format(case[1], case[2]*1000, case[3]*1000, case[4]*100, 1/case[5], worst, jerk, top))
    assert(worst < 3.5 and jerk < 40)
end
print("PASS forecast | driver state, input count, prediction under delay, jitter and loss")
