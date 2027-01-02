-- Drive two real ENet clients and synthetic Opus frames without a window or microphone.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Session = require("engine.client.session")
local Game = require("games.linden")
local Consent = require("games.linden.character.consent")
local Holdings = require("tests.holdings")
local Signal = require("tests.signal")

local function client(port, name)
    return Session.new(Game, {host = "127.0.0.1", port = tonumber(port), name = name})
end

local a, b = client(arg[2], arg[3]), client(arg[4], arg[5])
local world = require("engine.world").new(Game.layout)
Game.prepare(world)
b.replication = Game.replication.receiver(world)
-- Verify each direction separately using actual packets of synthetic speech.
local function probe(offset)
    local encoder, pending = opus.Encoder.new(), {}
    local probe = {heard = 0}
    function probe.send(client, i)
        local payload = encoder:encode(Signal.frame(offset + i))
        pending[payload] = true
        client:voice(payload)
    end
    function probe.receive(payload)
        assert(pending[payload], "Unexpected or duplicate voice packet")
        pending[payload] = nil
        probe.heard = probe.heard + 1
    end
    return probe
end

local fromA, fromB = probe(17), probe(70)
local function await(condition)
    local deadline = clock.now() + 5
    repeat
        a:poll(function(id, gain, bytes)
            assert(id == b.id and gain > 0)
            fromB.receive(bytes)
        end)
        b:poll(function(id, gain, bytes)
            assert(id == a.id and gain > 0)
            fromA.receive(bytes)
        end)
        assert(not a.closed, a.status)
        assert(not b.closed, b.status)
        if condition() then return end
        clock.sleep(1)
    until clock.now() > deadline
    local other = b.players[a.id]
    error(("ENet round-trip timeout: ticks %s/%s, heard %s/%s, wave %s"):format(
        tostring(a.tick), tostring(b.tick), tostring(fromB.heard), tostring(fromA.heard),
        tostring(other and other.state.wave)))
end

await(function() return a.count == 2 and b.count == 2 and a.profile and b.profile end)
assert(not a.profile.created and not b.profile.created)
assert(a.profile.consentDue and b.profile.consentDue)
for _, session in ipairs({a, b}) do session:action("agree " .. Consent.version) end
await(function() return not a.profile.consentDue and not b.profile.consentDue end)
a:action("start 28 " .. Holdings.basic(a.profile.code) .. " Anna Meier")
b:action("start 43 " .. Holdings.basic(b.profile.code) .. " Luca Weiß")
await(function() return a.profile.created and b.profile.created end)
assert(a.profile.name == "Anna Meier" and b.profile.name == "Luca Weiß")
assert(a.players[b.id].name == arg[5] and b.players[a.id].name == arg[3])
-- Allow unreliable voice frames to be lost. Speak until three distinct frames arrived
-- in both directions and the emote showed in the other player's snapshot.
a:action("wave")
local nextFrame, sent, waved = clock.now(), 0, false
await(function()
    if clock.now() >= nextFrame then
        sent = sent + 1
        if fromA.heard < 3 then fromA.send(a, sent) end
        if fromB.heard < 3 then fromB.send(b, sent) end
        nextFrame = clock.now() + 0.02
    end
    waved = waved or b.players[a.id].state.wave > 0
    return fromA.heard >= 3 and fromB.heard >= 3 and waved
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
dofile("engine/arrival.lua")(a, b, await)
a:action("app admin vehicle 10")
b:action("app admin vehicle 10")
await(function() return a.inbox.admin.status == "parked" and temporary() end)
assert(temporary().kind == 10 and not b.inbox.admin)
local nextAction = a.tick + 9
await(function() return a.tick >= nextAction end)
a:action("ride")
await(function() return temporary().driver == a.id and b.players[a.id].state.car == temporary().id end)
a:close("OK", 1)
b:close("OK", 1)
print("Two WSS sessions, escorted arrival, exclusive leadership grant, vehicle, ENet snapshots, wave and two-way Opus passed")
