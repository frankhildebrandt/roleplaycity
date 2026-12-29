-- Drive two real ENet clients and synthetic Opus frames without a window or microphone.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Session = require("engine.client.session")
local Game = require("games.linden")
local Signal = require("tests.signal")

local function client(port, name)
    return Session.new(Game, {host = "127.0.0.1", port = tonumber(port), name = name})
end

local a, b = client(arg[2], arg[3]), client(arg[4], arg[5])
local world = require("engine.world").new(Game.layout)
Game.prepare(world)
b.replication = Game.replication.receiver(world)
local sentA = opus.Encoder.new():encode(Signal.frame(18))
local sentB = opus.Encoder.new():encode(Signal.frame(71))
local heardA, heardB = false, false
local function await(condition)
    local deadline = clock.now() + 5
    repeat
        a:poll(function(id, gain, bytes)
            assert(id == b.id and gain > 0 and bytes == sentB)
            heardA = true
        end)
        b:poll(function(id, gain, bytes)
            assert(id == a.id and gain > 0 and bytes == sentA)
            heardB = true
        end)
        assert(not a.closed, a.status)
        assert(not b.closed, b.status)
        if condition() then return end
        clock.sleep(1)
    until clock.now() > deadline
    local other = b.players[a.id]
    error(("ENet round-trip timeout: ticks %s/%s, heard %s/%s, wave %s"):format(
        tostring(a.tick), tostring(b.tick), tostring(heardA), tostring(heardB),
        tostring(other and other.state.wave)))
end

await(function() return a.count == 2 and b.count == 2 and a.profile and b.profile end)
assert(not a.profile.created and not b.profile.created)
a:action("start 28 " .. a.profile.code .. " Anna Meier")
b:action("start 43 " .. b.profile.code .. " Luca Weiß")
await(function() return a.profile.created and b.profile.created end)
assert(a.profile.name == "Anna Meier" and b.profile.name == "Luca Weiß")
assert(a.players[b.id].name == arg[5] and b.players[a.id].name == arg[3])
-- Voice uses unreliable datagrams. Send a short burst and test the reliable emote independently.
a:action("wave")
local nextFrame, remaining, waved = clock.now(), 5, false
await(function()
    if remaining > 0 and clock.now() >= nextFrame then
        if not heardB then a:voice(sentA) end
        if not heardA then b:voice(sentB) end
        nextFrame, remaining = clock.now() + 0.02, remaining - 1
    end
    waved = waved or b.players[a.id].state.wave > 0
    return heardA and heardB and waved
end)


await(function() return a.inbox.admin end)
local before = a.inbox.admin
local credit = "app admin cash " .. before.revision .. " 125"
a:action(credit)
b:action(credit)
b:action("app econ view")
await(function() return a.inbox.admin ~= before and b.inbox.economy end)
assert(a.inbox.admin.status == "paid" and a.inbox.admin.cash == before.cash+125)
assert(not b.inbox.admin and b.inbox.economy.state.cash == before.cash)

local function temporary()
    local found
    for _, car in pairs(world.vehicles.list) do
        if car.temporary then
            assert(not found)
            found = car
        end
    end
    return found
end
a:action("app admin vehicle 10")
b:action("app admin vehicle 10")
await(function() return a.inbox.admin.status == "parked" and temporary() end)
assert(temporary().kind == 10 and not b.inbox.admin)
local nextAction = a.tick + 9
await(function() return a.tick >= nextAction end)
a:action("use")
await(function() return temporary().driver == a.id and b.players[a.id].state.car == temporary().id end)
a:close()
b:close()
print("Two WSS sessions, exclusive leadership grant, vehicle, ENet snapshots, wave and two-way Opus passed")
