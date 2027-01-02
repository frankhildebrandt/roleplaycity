local Corrections = require("engine.corrections")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local Snapshots = require("engine.snapshots")

local nan, endless = 0 / 0, math.huge
local lines, write = {}, Corrections.write
Corrections.write = function(text) lines[#lines + 1] = text end

-- A witness watches somebody whose values go wrong between two snapshots. Enough ticks pass for an idle one as well.
local function scene()
    local sim = Simulation.new(Game)
    local culprit, witness = assert(sim:join(1, "Anna")), assert(sim:join(2, "Ben"))
    culprit.x, culprit.z, witness.x, witness.z = 10, 20, 11, 20
    local encoder, decoder, tick = Snapshots.new(), Snapshots.new(), -1
    local function look()
        sim.tick = sim.tick + 7
        for _, player in pairs(sim.players) do sim.interest:update(player) end
        local view
        encoder:encode(sim, witness, Protocol.rows(sim), function(data)
            view = decoder:decode(data, Game, witness.id, tick) or view
        end)
        if view then
            tick = view.tick
            encoder:ack(tick)
        end
        return view
    end
    assert(look().players[1])
    return sim, culprit, look
end

local function heard(field, reason)
    assert(#lines == 1, field .. " was reported " .. #lines .. " times")
    assert(lines[1] == ("Corrected %s of player 1: %s"):format(field, reason), lines[1])
    lines = {}
end

-- Every bad number still gives the witness a complete picture, and the log hears of it exactly once.
local function numbers()
    local edge = Game.layout.size * (Game.layout.extent + 0.5)
    for _, case in ipairs({
        {"yaw", 4, 4 - 2 * math.pi}, {"yaw", -20, -20 + 6 * math.pi}, {"yaw", nan, 0}, {"yaw", endless, 0},
        {"speed", -1, 0}, {"speed", 101, 100}, {"speed", nan, 0}, {"speed", endless, 0},
        {"x", nan, 10}, {"x", endless, 10}, {"z", -endless, 20}, {"z", nan, 20},
    }) do
        local _, culprit, look = scene()
        local key, bad, good = unpack(case)
        for _ = 1, 3 do
            culprit[key] = bad
            local view = assert(look(), key .. " made the snapshot unreadable")
            assert(view.players[2] and math.abs(view.players[1][key] - good) < 0.001, key)
        end
        heard(key, bad ~= bad and "not a number" or math.abs(bad) == endless and "infinite" or "out of range")
    end
    local sim, culprit = scene()
    culprit.x = edge + 5
    local view = Protocol.readSnapshot(Protocol.snapshot(sim, culprit, Protocol.rows(sim)), Game)
    assert(view.players[1].x < edge and view.players[1].x > edge - 0.01)
    heard("x", "out of range")
end

-- A bad field of the state disappears alone. Everything else about the person stays.
local function states()
    for _, case in ipairs({
        {{wave = nan}, "wave", "not a number"}, {{wave = 9}, "wave"}, {{floor = -1}, "floor"}, {{mode = nan}, "mode", "not a number"},
        {{activity = 3, remaining = 7}, "activity"}, {{activity = 3, remaining = endless}, "remaining", "infinite"},
        {{lift = nan}, "lift", "not a number"}, {{lift = -2}, "lift"}, {{weapon = 1, aim = nan}, "aim", "not a number"},
        {{weapon = 63}, "weapon"}, {{influence = 31}, "influence"}, {{duty = 1, vest = 9}, "duty"},
        {{ragdoll = true, impact = nan}, "impact", "not a number"}, {{air = nan}, "air", "not a number"},
        {{tank = 3}, "tank"}, {{depth = 40, walk = 1}, "depth"}, {{gear = {back = "nothing"}}, "gear"},
        {{consume = "nothing", consumeAge = 1}, "consume"}, {{consume = "water", consumeAge = 90}, "consume"},
        {{consume = "water", consumeAge = nan}, "consumeAge", "not a number"}, {{cuffs = 9}, "cuffs"}, {{look = "broken"}, "look"},
    }) do
        local _, culprit, look = scene()
        local fields, key, reason = unpack(case)
        local own = culprit.state.look
        culprit.state.device = 2
        for field, value in pairs(fields) do culprit.state[field] = value end
        for _ = 1, 3 do
            local view = assert(look(), key .. " made the snapshot unreadable")
            local state = view.players[1].state
            assert(state.look == own and state.device == 2, key .. " took other fields along")
        end
        heard(key, reason or "out of range")
    end
end

-- Every way of walking arrives under every effect, on land, below a bandage and in the water. An unknown one in the water
-- does not pass for another pair.
local function effects()
    local Catalog = require("games.linden.influence.catalog")
    local sim, culprit, look = scene()
    local function both(fields)
        for key, value in pairs(fields) do culprit.state[key] = value end
        local view = assert(look())
        local own = Protocol.readSnapshot(Protocol.snapshot(sim, culprit, Protocol.rows(sim)), Game)
        return {view.players[1].state, own.players[1].state}
    end
    for _, depth in ipairs({false, 2}) do
        culprit.state.depth = depth or nil
        for walk = 1, 6 do
            for effect = 0, #Catalog do
                culprit.state.influence, culprit.state.dressed = effect > 0 and effect or nil, not depth and walk % 2 == 0 or nil
                for _, state in ipairs(both({walk = walk})) do
                    assert((state.walk or 1) == walk and (state.influence or 0) == effect and state.dressed == culprit.state.dressed)
                end
            end
        end
    end
    assert(#lines == 0)
    culprit.state.influence = 2
    for _, state in ipairs(both({walk = 7})) do assert(state.influence == 2) end
    heard("depth", "out of range")
end

-- The longest look needs more room than a change between two snapshots can name.
local function longest()
    local Look = require("games.linden.character.look")
    local _, culprit, look = scene()
    local design = Look.neutral()
    for key, limit in pairs(Look.limits) do if design[key] then design[key] = limit end end
    culprit.state.look = Look.encode(design)
    assert(#culprit.state.look > 255)
    for step = 1, 3 do
        culprit.state.wave = step / 10
        local state = look().players[1].state
        assert(state.look == culprit.state.look and math.abs(state.wave - step / 10) < 0.001)
    end
    assert(#lines == 0)
end

-- Two worlds with a sender and a receiver. Nobody else in the packet suffers from a broken car, chair or stretcher.
local function fleet()
    local World = require("engine.world")
    local server, client = World.new(Game.layout), World.new(Game.layout)
    Game.prepare(server)
    Game.prepare(client)
    local sender, receiver = Game.replication.sender(server), Game.replication.receiver(client)
    local tick = 0
    return server, client, function()
        tick = tick + 3
        local packets = 0
        sender:step(tick, {{id = 1, x = 0, z = 0}}, function(_, data)
            assert(receiver:receive(data), "Refused " .. data:sub(1, 5))
            packets = packets + 1
        end)
        receiver:update(1)
        return packets
    end
end

local function objects()
    local server, client, step = fleet()
    step()
    for i, case in ipairs({
        {"yaw", 9}, {"yaw", nan}, {"speed", 120}, {"speed", nan}, {"steer", 2}, {"wheel", endless}, {"x", nan},
        {"z", 1e9}, {"y", -5000}, {"gear", 40}, {"rpm", 1e6}, {"rpm", nan}, {"driver", 300}, {"signal", 7},
        {"dirt", nan}, {"dirt", 9}, {"energy", nan}, {"dents", 2^30}, {"doors", 4^9, true}, {"open", true, true},
    }) do
        local key, bad, garage = unpack(case)
        local car, neighbour = server.vehicles.list[i], server.vehicles.list[i + 40]
        assert(not garage or not car.spec.roof and not car.spec.emergency)
        car[key], neighbour.x, neighbour.dirt = bad, neighbour.x + 0.5, 1
        assert(step() > 0)
        car[key] = bad
        step()
        local copy = client.vehicles.list[i + 40]
        assert(math.abs(copy.x - neighbour.x) < 0.001 and copy.dirt == 1, key .. " held up the neighbour")
        assert(client.vehicles.list[i].x == client.vehicles.list[i].x)
        local quiet = key == "dirt" or key == "energy" or key == "dents"
        assert(#lines == (quiet and 0 or 1), key .. ": " .. table.concat(lines, ", "))
        lines = {}
    end
    for i, case in ipairs({{"qx", nan}, {"qw", 5}, {"x", nan}, {"held", 200}}) do
        local key, bad = unpack(case)
        local chair, neighbour = server.dynamic.list[i], server.dynamic.list[i + 20]
        chair[key], neighbour.y = bad, neighbour.y + 1
        step()
        step()
        assert(math.abs(client.dynamic.list[i + 20].y - neighbour.y) < 0.001, key .. " held up the neighbour")
        assert(#lines >= 1)
        lines = {}
    end
end

-- The driver gets no state without a place, and the numbers of the others stay readable.
local function helm()
    local Helm = require("games.linden.replication.helm")
    local car = {id = 1, clock = 3, x = 1, y = 2, z = 3, yaw = nan, vx = endless, speed = -endless}
    local _, state = Helm.read(Helm.write(car, 9))
    assert(state.x == 1 and state.yaw == 0 and state.vx > 100 and state.speed < -100)
    car.x = nan
    assert(not Helm.write(car, 9))
end

local function stretchers()
    local Stretchers = require("games.linden.replication.stretchers")
    local function litter(x) return {car = 5, stage = "free", x = x, z = 2, yaw = 1, floor = 0} end
    local moved = Stretchers.diff({list = {litter(nan), litter(4)}, news = {true, true}})
    local list = {}
    local known = {list = list, add = function(_, id, car) list[id] = {car = car} return list[id] end}
    assert(#moved == 1 and Stretchers.receive(known, moved[1]) and not list[1] and list[2].x == 4)
    assert(#lines == 1)
    lines = {}
end

-- A line of a bag that cannot be read again never reaches the square.
local function bags()
    local Cells = require("games.linden.ground.cells")
    local bag = require("games.linden.economy.bags").new("shopping")
    local function readable(yaw) return Cells.readable(Cells.line({x = 1, z = 2, yaw = yaw, floor = 0}, bag)) end
    assert(readable(-3.14) and not readable(12) and not readable(nan))
    local f = require("tests.economy.fixture").new()
    local p = f:join(1, "Nora")
    p.x, p.z, p.yaw = 2, 5, 14
    local spot = assert(require("games.linden.ground.spot")(f.sim.world, p, {}))
    assert(math.abs(spot.yaw - (14 - 4 * math.pi)) < 0.01)
end

numbers()
states()
effects()
longest()
objects()
helm()
stretchers()
bags()
Corrections.write = write
