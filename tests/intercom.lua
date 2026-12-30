local Game = require("games.linden")
local Client = require("engine.client")
local Loudspeaker = require("games.linden.klint.kcpd.lobby.loudspeaker")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Voice = require("engine.voice")
local World = require("engine.world")

-- Two real connections: the switch travels as an action, the state with the doors and the voice through the relay.
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local wire = opus.Encoder.new():encode(require("tests.signal").frame(61))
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
            local speaker, listener = self.session.players[id], self.session.players[self.session.id]
            self.world.open = self.session.open
            local audible, rise, muffle, source = Game.voice.gain(self.world, speaker, listener, actors)
            self.heard = {server = gain, client = audible, source = source}
            self.voice:receive(speaker, listener, self.camera, audible, packet, sequence, rise, muffle, source)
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
local function settle() for _ = 1, 20 do await("frame", function() return true end) clock.sleep(2) end end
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

local function say(from, to)
    to.heard = nil
    from.session:voice(wire, 0)
    settle()
    return to.heard
end
local function press(name, box, state)
    settle()
    operator.session:action(name)
    await(name, function()
        return (operator.session.open[box.id] or false) == state and (suspect.session.open[box.id] or false) == state
    end)
end
assert(not say(suspect, operator) and not say(operator, suspect), "The mirror is soundproof")
press("listen", desk.listen, true)
local heard = assert(say(suspect, operator), "Nothing came out of the loudspeaker")
assert(heard.source == desk.listen and heard.client > 0.8 and math.abs(heard.server - heard.client) < 0.05)
assert(operator.stats.peak > 0 and operator.voice.listeners[suspect.session.id].tone)
assert(not say(operator, suspect), "Listening must not open the microphone")
press("talk", desk.talk, true)
heard = assert(say(operator, suspect), "The operator stayed silent")
assert(heard.source == desk.talk and heard.client > 0.8 and suspect.stats.peak > 0)
press("listen", desk.listen, false)
assert(not say(suspect, operator) and say(operator, suspect))
put(operator, desk.x + 3, desk.z + 3.4)
await("unmanned", function() return not suspect.session.open[desk.talk.id] end)
assert(not say(operator, suspect))
for _, person in ipairs(people) do
    person.voice:close()
    person.session:close("Test")
end
print("PASS intercom switches, both directions, soundproof default and unmanned desk")
