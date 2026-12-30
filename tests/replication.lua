package.path = "./?.lua;./?/init.lua;" .. package.path

local World = require("engine.world")
local Game = require("games.linden")
local Chassis = require("games.linden.vehicles.chassis")
local Replication = Game.replication

-- Use the real placement catalogue and collision updates, with no hosts or devices.
local function island()
    local world = World.new(Game.layout)
    Game.prepare(world)
    return world
end

-- Let the screen reach a tick of the server.
local function show(receiver, tick)
    local line = receiver.timeline
    receiver:update((tick + line.delay - line.tick) / 60)
    assert(math.abs(line.shown - tick) < 1e-6)
end

local function near(a, b)
    assert(math.abs(a - b) < 0.00051, ("%f expected near %f"):format(a, b))
end

local function clients(count)
    local players = {}
    for id = 1, count do players[id] = {id = id, x = id <= 64 and 0 or 3000, z = 0} end
    return players
end

local peak = 0
local function check(data)
    assert(data:sub(1, 4) == "obj " and #data <= 1024)
    peak = math.max(peak, #data)
end

-- Damage both headers and individual fields, including the last row of a valid batch.
local function malformed(receiver, data)
    local first = assert(data:find("\n")) + 1
    local function replace(offset, bytes)
        return data:sub(1, first + offset - 1) .. bytes .. data:sub(first + offset + #bytes)
    end
    for _, bad in ipairs({
        false, {}, "", "obj ", "obj 0 U0\n", data:sub(2), data .. "!", data:sub(1, -2), data:sub(1, -25),
        data:rep(32), data:gsub("obj %d+", "obj 1000000000000"), data:gsub("U2", "X2"),
        replace(0, "?"), replace(1, "\0\0"), replace(3, "\129"), replace(4, "\255\255"),
        replace(8, "\0\0"), replace(16, "\0\0"), replace(18, "\255\255"), replace(20, "\255\255"),
        replace(24, data:sub(first, first + 23)), replace(25, "\255\255"), replace(27, "\255"),
        replace(40, ("\128\0"):rep(4)), replace(40, ("\255"):rep(8)),
    }) do
        assert(not receiver:receive(bad))
    end
end

local function transitions()
    local server, client, players = island(), island(), clients(1)
    local sender, receiver = Replication.sender(server), Replication.receiver(client)
    local car, copy = server.vehicles.list[1], client.vehicles.list[1]
    local chair = client.dynamic.list[257]
    local function packet(tick, reliable)
        local result
        sender:step(tick, players, function(id, data, channel)
            check(data)
            assert(id == 1 and channel == reliable and not result)
            result = data
        end)
        return assert(result)
    end

    sender:step(0, players, error)
    local a, b = math.sin(1.55), math.cos(1.55)
    server.dynamic:set(257, 0, 1, 0, 0, a, 0, b, 127, false)
    car.driver, car.yaw, car.wheel = 128, 3.1, 3.1
    local start = packet(3, true)
    malformed(receiver, start)
    receiver:update(1)
    assert(not copy.driver and #client.dynamic.moved == 0)
    assert(receiver:receive(start) and not receiver:receive(start))
    show(receiver, 3)
    assert(copy.driver == 128 and chair.held == 127 and not chair.asleep)

    -- Both angles and the quaternion cross the half-turn boundary.
    car.x, car.yaw, car.wheel, car.speed, car.steer = car.x + 1, -3.1, -3.1, -5, 0.62
    server.dynamic:set(257, 1, 2, -1, 0, -a, 0, b, 127, false)
    sender:step(4, players, error)
    local moving = packet(6, false)
    assert(receiver:receive(moving))
    show(receiver, 4.5)
    near(copy.x, car.x - 0.5)
    near(math.abs(copy.yaw), math.pi)
    near(math.abs(copy.wheel), math.pi)
    near(copy.steer, 0.31)
    assert(math.abs(copy.speed + 2.5) < 0.002)
    near(chair.x, 0.5)
    near(chair.y, 1.5)
    near(chair.z, -0.5)
    near(chair.qw, 0)
    near(math.abs(chair.qy), 1)
    local middle = chair.qy
    show(receiver, 6)
    assert(middle * chair.qy > 0)
    near(copy.x, car.x)

    -- New motion overtakes a reliable driver change. The chair in that event must still land.
    car.driver = 1
    server.dynamic:set(257, 1, 0.5, -1, 0, 0, 0, 1, nil, true)
    local landing = packet(9, true)
    car.x = car.x + 1
    assert(receiver:receive(packet(12, false)) and receiver:receive(landing))
    assert(not receiver:receive(moving) and not receiver:receive(landing))
    show(receiver, 12)
    assert(copy.driver == 1 and chair.asleep and not chair.held)
    near(copy.x, car.x)
    near(chair.y, 0.5)

    -- Restore the exact static mesh even with the opposite quaternion sign.
    local home = chair.home
    server.dynamic:set(257, home.x, home.y, home.z, 0, -home.qy, 0, -home.qw, nil, true)
    car.speed = 0
    assert(receiver:receive(packet(15, true)))
    show(receiver, 15)
    assert(#client.dynamic.moved == 0 and not next(client.dynamic.hidden) and copy.speed == 0)
    car.steer = 0
    packet(18, false)
    sender:step(21, players, error)
    assert(receiver:receive(packet(30, true)))
    show(receiver, 30)
    assert(copy.steer == 0)
    sender:step(60, players, error)

    -- At 20 m/s one dropped sample hides almost an entire wheel revolution.
    car.speed, car.yaw, car.wheel = 20, 0, 0
    assert(receiver:receive(packet(63, false)))
    show(receiver, 63)
    car.z, car.wheel = car.z - 1, -1 / Chassis.radius
    packet(66, false)
    car.z, car.wheel = car.z - 1, Chassis.angle(-2 / Chassis.radius)
    assert(receiver:receive(packet(69, false)))
    show(receiver, 66)
    near(copy.wheel, -1 / Chassis.radius)
    show(receiver, 69)
    near(copy.wheel, car.wheel)

    -- A jump out of sight must remove the car from its old location immediately.
    car.x, car.z = -952, -6513
    assert(receiver:receive(packet(72, true)))
    assert(copy.x == car.x and copy.z == car.z)
end

-- Vary latency, reverse batches, drop every fifth movement and fast-travel mid-stream.
local function traffic()
    local world, players, queue, counts = island(), clients(128), {}, {}
    local sender, car = Replication.sender(world), world.vehicles.list[1]
    local client, observer, newcomer = island(), island(), island()
    local receivers = {[1] = Replication.receiver(client), [128] = Replication.receiver(observer)}
    local frame, bytes, drops = 0, 0, 0
    local function send(id, data, reliable)
        check(data)
        if not reliable then
            counts[id] = (counts[id] or 0) + 1
            if id == 1 then bytes = bytes + #data end
        end
        if not receivers[id] then return end
        if not reliable and frame % 5 == 0 then drops = drops + 1 return end
        local due = frame + (frame % 3 == 0 and 4 or 0)
        queue[due] = queue[due] or {}
        table.insert(queue[due], {receiver = receivers[id], data = data})
    end
    -- The screen shows a moving car one sample and the reserve behind the server.
    local function trails(copy)
        local gap = car.x - copy.x
        assert(gap >= 0 and gap < 3.1, gap)
    end
    sender:step(0, players, error)
    car.driver, car.speed = 1, 20
    for i = 0, 90 do
        frame = i
        if i == 33 then
            sender:leave(64)
            receivers[64] = Replication.receiver(newcomer)
        end
        if i == 41 then players[128].x = 0 end
        if i <= 80 then
            car.x = car.x + 1
            world.dynamic:set(1, i / 5, 1, 0, 0, 0, 0, 1, 2, false)
        elseif i == 81 then
            car.driver, car.speed = nil, 0
            world.dynamic:set(1, 16, 0.7, 0, 0, 0, 0, 1, nil, true)
        end
        sender:step(3 * (i + 1), players, i <= 81 and send or error)
        local messages = queue[i] or {}
        for j = #messages, 1, -1 do messages[j].receiver:receive(messages[j].data) end
        for _, receiver in pairs(receivers) do receiver:update(0.05) end
        if i == 34 or i == 37 then
            trails(newcomer.vehicles.list[1])
            assert(newcomer.vehicles.list[1].driver == 1 and newcomer.dynamic.list[1].held == 2)
        end
        if i == 44 then trails(observer.vehicles.list[1]) end
    end
    assert(drops > 0 and counts[1] == 80 and counts[127] == 4 and counts[128] == 42)
    for _, peer in ipairs({client, observer, newcomer}) do
        local vehicle, body = peer.vehicles.list[1], peer.dynamic.list[1]
        near(vehicle.x, car.x)
        near(body.x, 16)
        assert(body.asleep and not body.held and not vehicle.driver and vehicle.speed == 0)
    end
    return bytes
end

-- All objects have moved before the first join. No per-observer retransmission at rest.
local function join()
    local server, client, players = island(), island(), clients(128)
    local sender = Replication.sender(server)
    for _, car in ipairs(server.vehicles.list) do car.x = car.x - 900 end
    for id, p in ipairs(server.dynamic.list) do
        server.dynamic:set(id, p.x + 1000, p.y, p.z, 0, p.qy, 0, p.qw, nil, true)
    end
    sender:step(3, {}, error)
    local receiver, parts, total = Replication.receiver(client), {}, 0
    sender:step(999999999990, players, function(id, data, reliable)
        check(data)
        assert(reliable)
        total = total + 1
        if id == 128 then parts[#parts + 1] = data end
    end)
    local rows = #server.vehicles.list + #server.dynamic.list
    local perPacket = math.floor((1024 - #"obj 999999999990 I99\n") / 24)
    assert(#parts == math.ceil(rows / perPacket) and total == 128 * #parts)
    for i = #parts, 1, -1 do assert(receiver:receive(parts[i])) end
    for i, car in ipairs(server.vehicles.list) do near(client.vehicles.list[i].x, car.x) end
    for i, p in ipairs(server.dynamic.list) do near(client.dynamic.list[i].x, p.x) end
    sender:step(999999999993, players, error)
    sender:leave(128)
    receiver = Replication.receiver(client)
    assert(#client.dynamic.moved == 0 and not next(client.dynamic.hidden))
    sender:step(999999999996, players, function(id, data, reliable)
        assert(id == 128 and reliable and receiver:receive(data))
    end)
    near(client.dynamic.list[257].x, server.dynamic.list[257].x)
    sender:step(999999999999, players, error)
    Replication.receiver(client)
    Replication.sender(island()):step(3, players, error)
    assert(#client.dynamic.moved == 0 and not next(client.dynamic.hidden))
    near(client.vehicles.list[1].x, server.vehicles.list[1].x + 900)
    return #parts
end

transitions()
local bytes, parts = traffic(), join()
print(("Offline, 128 observers, %d B in 4 s nearby, %d join parts, %d B peak"):format(bytes, parts, peak))
