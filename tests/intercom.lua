local Game = require("games.linden")
local Client = require("engine.client")
local Loudspeaker = require("games.linden.klint.kcpd.lobby.loudspeaker")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Signal = require("tests.signal")
local Voice = require("engine.voice")
local World = require("engine.world")

-- Two real connections: the switch travels as an action, the state with the doors and the voice through the relay.
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local pending, seed = {}, 60
local desk = Loudspeaker.desks[1]
local people = {}
for i, name in ipairs({"Mira", "Paul"}) do
    local devices = require("tests.devices").new(i)
    local actors = setmetatable({}, {__index = function() return {earY = desk.listen.head - 0.7} end})
    people[i] = setmetatable({
        session = Session.new(Game, {host = host, port = server.host:port(), name = name}),
        game = Game, world = World.new(Game.layout), voice = Voice.new(devices), stats = devices.stats,
        style = {}, camera = {yaw = 0, pitch = 0}, actors = {visible = actors},
    }, Client)
    people[i].listen = function(self)
        self.session:poll(function(id, gain, packet, _, sequence)
            local burst = assert(pending[packet], "Unexpected, duplicate or muted intercom frame")
            pending[packet] = nil
            assert(burst.listener == self and burst.speaker == id, "Wrong intercom direction")
            local speaker, listener = self.session.players[id], self.session.players[self.session.id]
            self.world.open = self.session.open
            local audible, rise, muffle, source = Game.voice.gain(self.world, speaker, listener, actors)
            assert(source == burst.box and audible > 0.8 and math.abs(gain - audible) < 0.05)
            self.voice:receive(speaker, listener, self.camera, audible, packet, sequence, rise, muffle, source)
            burst.count = burst.count + 1
        end)
    end
end
local operator, suspect = people[1], people[2]
local function await(what, condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for _, person in ipairs(people) do person:listen() end
        if condition() then return end
    until clock.now() >= deadline
    error("Timeout: " .. what)
end
await("join", function() return operator.session.count == 2 and suspect.session.count == 2 end)
local function put(person, x, z)
    local p = server.sim.players[person.session.id]
    p.x, p.z = x, z
    await("move", function()
        local me = person.session.players[person.session.id]
        return math.abs(me.x - x) < 0.01 and math.abs(me.z - z) < 0.01
    end)
end
put(suspect, desk.x + 3, desk.z - 3)
put(operator, desk.x + 3, desk.z + 1.7)
await("both visible", function() return suspect.session.players[operator.session.id] and operator.session.players[suspect.session.id] end)

-- Send real 20 ms frames. ENet can drop individual packets even on loopback.
-- Match each packet to its original direction, even if it arrives after a switch.
local function say(from, to, box)
    local burst = {speaker = from.session.id, listener = to, box = box, count = 0}
    if not box then
        local sim = server.sim
        assert(Game.voice.gain(sim.world, sim.players[burst.speaker], sim.players[to.session.id]) == 0,
               "The server would relay a muted voice")
    end
    local encoder, before = opus.Encoder.new(), to.stats.received
    for sequence = 0, 3 do
        seed = seed + 1
        local packet = encoder:encode(Signal.frame(seed))
        if box then pending[packet] = burst end
        from.session:voice(packet, sequence)
        local nextFrame = clock.now() + 0.020
        await("speech", function() return clock.now() >= nextFrame end)
    end
    if box then
        await(box == desk.listen and "interview to desk" or "desk to interview", function() return burst.count >= 2 end)
        assert(to.stats.received >= before + 2 and to.stats.peak > 0)
    end
end

local function press(name, box, state)
    local player = server.sim.players[operator.session.id]
    await("switch ready", function() return server.sim.tick >= (player.nextAction or 0) end)
    operator.session:action(name)
    await(name, function()
        return (operator.session.open[box.id] or false) == state and (suspect.session.open[box.id] or false) == state
    end)
end
say(suspect, operator)
say(operator, suspect)
press("listen", desk.listen, true)
say(suspect, operator, desk.listen)
assert(operator.voice.listeners[suspect.session.id].tone)
say(operator, suspect)
press("talk", desk.talk, true)
say(operator, suspect, desk.talk)
press("listen", desk.listen, false)
say(suspect, operator)
say(operator, suspect, desk.talk)
put(operator, desk.x + 3, desk.z + 3.4)
await("unmanned", function() return not suspect.session.open[desk.talk.id] end)
say(operator, suspect)
for _, person in ipairs(people) do
    person.voice:close()
    person.session:close("Test")
end
print("PASS intercom switches, both directions, soundproof default and unmanned desk")
