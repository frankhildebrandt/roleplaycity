local Game = require("games.linden")
local shift = require("tests.shift")
local Signal = require("tests.signal")
local Look = require("games.linden.character.look")

local server, connect = require("tests.loopback")()
-- The first look around builds the blocks there. That takes longer than a whole round trip on loopback, and ENet would
-- hold back voice frames for a while afterwards.
server.sim.world:openDoorsNear(Game.spawn(1, "Anna"), Game.visibility, function() end)
local a, b = connect("Anna"), connect("Ben")
local encoder = opus.Encoder.new()
local pending, seed = {}, 24
local function receive(id, gain, bytes)
    assert(id == a.id and gain > 0.5)
    local burst = assert(pending[bytes], "Unexpected, duplicated or out-of-range voice frame")
    pending[bytes] = nil
    burst.count = burst.count + 1
end

local function await(condition)
    local deadline = clock.now() + 3
    repeat
        server:poll(1)
        server:update()
        a:poll()
        b:poll(receive)
        assert(not a.closed, a.status)
        if condition() then return end
    until clock.now() >= deadline
    error("Network timeout")
end

-- Exercise a short stream at the real cadence. ENet may drop a datagram even on loopback.
local function speak(audible)
    local burst = {count = 0}
    for _ = 1, 3 do
        seed = seed + 1
        local packet = encoder:encode(Signal.frame(seed))
        if audible then pending[packet] = burst end
        a:voice(packet)
        local nextFrame = clock.now() + 0.020
        await(function() return clock.now() >= nextFrame end)
    end
    if audible then await(function() return burst.count >= 2 end) end
end

await(function() return a.count == 2 and b.count == 2 end)
assert(a.id ~= b.id and a.players[b.id].name == "Ben")
speak(true)
a:action("wave")
a:move(0, -1, false)
local before = a.players[a.id].z
await(function() return b.players[a.id].state.wave > 0 and b.players[a.id].z < before end)
local first, second = server.sim.players[a.id], server.sim.players[b.id]
first.x, first.z, second.x, second.z = -2.1, -2.6, -5.4, -2.6
a:move(0, 0, false)
await(function() return server.sim.tick >= first.nextAction and first.speed == 0 end)
a:action("use")
b:action("use")
await(function() return a.players[b.id].state.sitting and b.players[a.id].state.sitting end)
assert(first.yaw > 0 and second.yaw < 0 and first.state.sitting and second.state.sitting)
speak(true)
local editor
if not dedicated then
    editor = require("games.linden.editor").new({name = "Anna", hidden = true}, {})
    editor:open(a.players[a.id])
end
local draft = editor and editor.draft or Look.decode(a.players[a.id].state.look)
draft.hair, draft.outfit, draft.height = Look.limits.hair, 7, 9
draft.tilt, draft.browHeight, draft.corners = 2, 6, 3
draft.shape, draft.spacing = 9, 7
draft.trousers, draft.outfit, draft.lower, draft.jacket = 8, 8, 4, 3
draft.ringR3, draft.ringR4, draft.ringR5, draft.ringL1 = 4, 4, 4, 2
draft.gloves, draft.shoes, draft.socks, draft.mask = 3, 4, 2, 4
draft.blush, draft.eyeliner, draft.lashes, draft.lipstick, draft.eyeshadow = 4, 4, 4, 6, 8
local code = Look.encode(draft)
assert(#code == 30 and code:find("-", 1, true) and code:sub(-2, -2) == "_")
if editor then
    editor:save()
else
    await(function() return server.sim.tick >= first.nextAction end)
    a:action("ch:" .. code)
end
await(function()
    if editor then editor:sync(a) end
    return b.players[a.id].state.look == code and a.players[a.id].state.look == code
end)
assert(b.players[a.id].state.sitting and b.players[b.id].state.look == second.state.look)
await(function() return server.sim.tick >= first.nextAction end)
a:action("ch:9999999999999999")
a:action("ch:_" .. code:sub(2))
a:action("use")
await(function() return not b.players[a.id].state.sitting end)
assert(b.players[a.id].state.look == code)
local departed = b.id
b:close("Test complete")
await(function() return a.count == 1 and not a.players[departed] end)
server.sim.environment:setClock({mode = "cycle", startHour = 21, dayMinutes = 360})
server.sim.environment:setWeather("rain", 0)
b = connect("Clara")
await(function() return b.count == 2 and b.environment and b.players[a.id].state.look == code end)
assert(b.environment.weather[2] == 1 and b.environment.rate == 4)
await(function() return a.environment and a.environment.weather[2] == 1 and a.environment.rate == 4 end)
local now = clock.now()
assert(math.abs(a.environment:at(now).stamp - b.environment:at(now).stamp) < 1)
assert(os.date("!%H", math.floor(a.environment:at(now).stamp)) == "21")
assert(b.players[b.id].state.look == Game.spawn(b.id, "Clara").state.look)

-- A long report crosses several datagrams in both directions, any other long message is ignored.
shift(first, 3)
await(function() return a.inbox.files.units end)
local page = ("Ö"):rep(900)
a:action("app write news " .. page)
a:action("app file save 0\t0\teinsatz\t0\t\t\t\t\t\nLang\n" .. page .. "\n" .. page .. "\n" .. page)
await(function() return a.inbox.files.outcome end)
a:action("app file read " .. a.inbox.files.outcome.saved)
await(function() return a.inbox.files.answers.record end)
assert(a.inbox.files.answers.record.values[3] == page and not next(b.inbox.files.answers) and not b.inbox.files.units)
shift(first)
await(function() return not a.inbox.files.units end)
await(function() return server.sim.tick >= first.nextAction end)
a:action("travel:kap")
await(function()
    return a.players[a.id].z < -6500 and not a.players[b.id] and not b.players[a.id]
end)
speak(false)
local silence = server.sim.tick
await(function() return server.sim.tick > silence + 9 end)
b:action("travel:kap")
await(function() return a.players[b.id] and b.players[a.id] end)
assert(b.players[a.id].state.look == code and b.players[b.id].z < -6500)
speak(true)

-- After travelling together both clients can operate the same cell door from either side.
local gate = server.sim.world.objects.polizeiDoors[2]
local west, east = server.sim.players[a.id], server.sim.players[b.id]
local function ready()
    return server.sim.tick >= west.nextAction and server.sim.tick >= east.nextAction
end
await(ready)
a:action("travel:stadt")
b:action("travel:stadt")
await(function()
    return ready() and math.abs(west.x - gate.x) < 10 and math.abs(east.x - gate.x) < 10
end)
west.x, west.z = gate.x, gate.z + 1
east.x, east.z = gate.x, gate.z - 1
a:action("use")
await(function() return a.open[gate.id] and b.open[gate.id] end)
b:action("use")
await(function() return not a.open[gate.id] and not b.open[gate.id] end)

-- Only the officer needs a roster entry. Both sessions must see the same vest and rank.
local roster = server.sim.world.roster
roster.list["Anna:0"] = server.sim.world.jobs.ranks[3]
roster:check(west)
west.x, west.z, west.state.floor = 620, 12008.5, 1
east.x, east.z, east.state.floor = 622, 12008.5, 1
await(function() return ready() and not west.state.activity and b.players[a.id] and b.players[a.id].z > 12000 end)
local function uniform(action, rank, vest)
    a:action(action)
    await(function()
        local owner, peer = a.players[a.id].state, b.players[a.id].state
        return ready() and owner.duty == rank and peer.duty == rank and owner.vest == vest and peer.vest == vest
    end)
    assert(b.players[a.id].state.look == code)
end
uniform("duty", 3)
uniform("vest", 3, 1)
uniform("vest", 3, 2)
uniform("vest", 3, 3)
uniform("duty", nil)

-- Both clients must accept a live change, even if the new clock runs backwards.
local function checkTime(settings, expected)
    local prior = a.environment.seconds
    server.sim.environment:setClock(settings)
    await(function()
        return a.environment.seconds > prior and a.environment.rate == 1
            and a.environment.seconds == b.environment.seconds
    end)
    local at = clock.now()
    local one, two = a.environment:at(at), b.environment:at(at)
    assert(math.abs(one.stamp - two.stamp) < 0.1)
    assert(math.abs(one.stamp - expected()) < 1 and one.weather[2] == 1)
end
checkTime({mode = "utc", offsetMinutes = -210}, function() return clock.unix() - 210 * 60 end)
checkTime({mode = "realtime", offsetMinutes = 90}, function()
    local calendar = require("games.linden.environment.calendar").new({mode = "realtime"})
    return calendar:read(0, clock.unix()) + 90 * 60
end)
b:close("Test complete")
a:close("Test complete")
