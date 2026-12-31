local Game = require("games.linden")
local Client = require("engine.client")
local Protocol = require("engine.protocol")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Voice = require("engine.voice")
local Radio = Game.radio

local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local wire = opus.Encoder.new():encode(require("tests.signal").frame(61))
local people = {}
for i, name in ipairs({"Frank", "Mira", "Paul", "Nora"}) do
    people[i] = {session = Session.new(Game, {host = host, port = server.host:port(), name = name}), frames = {}}
    people[i].hear = function(id, _, packet, line, sequence)
        assert(packet == wire)
        table.insert(people[i].frames, {id = id, line = line, sequence = sequence})
    end
end
local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for _, person in ipairs(people) do person.session:poll(person.hear) end
        if condition() then return end
    until clock.now() >= deadline
    error("Radio timeout")
end
await(function()
    for _, person in ipairs(people) do if person.session.count ~= 4 then return false end end
    return true
end)
local function player(i) return server.sim.players[people[i].session.id] end

-- Frank and Mira are police on two islands, Paul works at the hospital beside Frank and Nora is a civilian.
player(1).state.duty, player(2).state.duty, player(3).state.duty = 2, 4, 7
player(2).x, player(2).z = 620, 12000
await(function()
    local me = people[2].session
    return me.players[me.id].state.duty == 4 and me.players[me.id].z > 10000 and not me.players[people[1].session.id]
end)
-- ENet may drop a single voice packet even on loopback. Speak for four frames of 20 ms and expect at least one of each.
for sequence = 0, 3 do
    people[1].session:voice(wire, 47 + sequence, Protocol.radio)
    people[4].session:voice(wire, 3 + sequence, Protocol.radio)
    people[3].session:voice(wire, 9 + sequence, Protocol.radio)
    people[1].session:voice(wire, 147 + sequence)
    local due = clock.now() + 0.020
    await(function() return clock.now() >= due end)
end
await(function() return #people[2].frames >= 1 and #people[3].frames >= 1 and #people[4].frames >= 1 end)
for _ = 1, 20 do await(function() return true end) clock.sleep(2) end

-- Every frame that arrived must come from Frank, on the expected line and only once.
local function heard(person, line, first)
    local seen = {}
    for _, frame in ipairs(person.frames) do
        assert(frame.id == people[1].session.id, "The channel must name a speaker outside the view")
        assert(frame.line == line and frame.sequence >= first and frame.sequence <= first + 3)
        assert(not seen[frame.sequence], "Duplicate voice frame")
        seen[frame.sequence] = true
    end
end
heard(people[2], Protocol.radio, 47)
heard(people[3], nil, 147)
heard(people[4], nil, 147)
assert(#people[1].frames == 0)
player(2).economy.rest = 5
assert(not Radio.channel(player(2)) and Radio.channel(player(1)) and not Radio.channel(player(4)))
for _, person in ipairs(people) do person.session:close("Test") end

for _, n in ipairs({0, 32, 255}) do
    local packet, line, sequence = Protocol.readAudio(Protocol.audio(wire, Protocol.radio, n))
    assert(packet == wire and line == Protocol.radio and sequence == n)
end

-- The armoured vests on Klint carry the set on the right of the chest. All others wear the headset on the left.
local function wearing(z, duty, vest) return Radio.place({z = z, state = {duty = duty, vest = vest}}) end
local headset, chest = wearing(0, 2), wearing(12000, 2, 2)
assert(headset.left == 1 and headset.right == 0 and headset.tone == "radio")
assert(chest == wearing(12000, 5, 3) and chest.azimuth > 0 and chest.elevation < 0)
assert(wearing(12000, 2, 1) == headset and wearing(0, 2, 2) == headset and wearing(12000, 8) == headset)
local devices = require("tests.devices").new(5)
local voice = Voice.new(devices)
voice:direct(Protocol.radio, wire, 0, headset, 2)
assert(devices.stats.right == 0 and devices.stats.left > 0)
for _, headphones in ipairs({true, false}) do
    voice.headphones = headphones
    voice:direct(Protocol.radio, wire, 0, chest, 3)
    assert(devices.stats.right > devices.stats.left and devices.stats.left > 0)
end
voice:direct("88", wire, 0, Game.voice.receiver({}))
assert(devices.stats.left == 0 and devices.stats.right > 0)
assert(voice.listeners[-2].stream ~= voice.listeners[-3].stream and voice.listeners[0])
voice:update({}, "88", 1)
assert(voice.listeners[-2] and voice.listeners[-3] and voice.listeners[0])
voice:update({}, nil, nil)
assert(not next(voice.listeners))

-- The radio key takes over from the room. Letting go while V is still held must not reopen the room.
local keys, sent, focus = {}, {}, true
local me = {id = 1, state = {duty = 2}}
local client = setmetatable({
    game = Game, voice = Voice.new(devices),
    session = {id = 1, players = {me}, inbox = {}, voice = function(_, _, _, line) sent[#sent+1] = line or "room" end},
    style = {pushToTalk = function() return keys.talk end, pushToRadio = function() return keys.radio end},
}, Client)
local function transmit(talk, radio)
    keys.talk, keys.radio, sent = talk, radio, {}
    for _ = 1, 3 do
        client:transmit(talk and focus, focus)
        clock.sleep(22)
    end
    return sent[#sent]
end
assert(transmit(true, false) == "room")
assert(transmit(true, true) == Protocol.radio)
assert(not transmit(true, false), "Released radio leaked into the room")
transmit(false, false)
assert(transmit(true, false) == "room")
transmit(false, false)
assert(transmit(false, true) == Protocol.radio)
client.session.inbox.line = "12"
assert(transmit(false, true) == Protocol.radio, "The radio also works during a call")
focus = false
assert(not transmit(false, true))
focus, me.state.duty = true, nil
assert(not transmit(false, true), "Nobody transmits off duty")

-- A key held through a lost focus or a change of department stays silent until it is pressed again.
client.session.inbox.line, me.state.duty = nil, 2
transmit(false, false)
assert(transmit(false, true) == Protocol.radio)
focus = false
assert(not transmit(false, true))
focus = true
assert(not transmit(false, true) and client.blocked, "The radio resumed with the window")
transmit(false, false)
assert(transmit(false, true) == Protocol.radio)
me.state.duty = 7
assert(not transmit(false, true) and client.blocked, "Police speech reached the hospital")
assert(not transmit(true, true), "A cut radio key opened the room")
transmit(false, false)
assert(not client.blocked and transmit(false, true) == Protocol.radio)
transmit(false, false)
assert(transmit(true, false) == "room")
client.voice:close()
print("PASS radio channels, body positions, wire format and key handover")
