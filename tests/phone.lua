local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Text = require("games.linden.social.text")
local Voice = require("engine.voice")

local sms = "Grüße aus dem Café! Weißt du, wo wir uns treffen?"
assert(Text.valid(sms) and Text.length("Öl für 2") == 8)
assert(Text.erase("Straß") == "Stra" and Text.append("Ö", 223) == "Öß")
assert(Text.trim("  Hi  ") == "Hi" and Text.valid(string.rep("ä", 180)))
for _, text in ipairs({"", "  ", "a\0b", "a\nb", "\128", "\195", "\194\128", string.rep("a", 181)}) do
    assert(not Text.valid(text))
end
assert(not Protocol.readAudio("\0 1 bad"))

local function frame(seed)
    return opus.Encoder.new():encode(require("tests.signal").frame(seed))
end
local private = {a = frame(27), b = frame(28)}
local public = {a = frame(31), b = frame(32)}
local nearby = {b = frame(35)}
local a, b, bystander

-- Each end owns its decoder and output, even when both directions use the same packet number.
local function endpoint(session, source)
    local devices = require("tests.devices").new(49)
    local voice = Voice.new(devices)
    return voice, devices.stats, function(id, gain, bytes, line, sequence)
        assert(line and line == session():line() and id == 0 and gain == 1 and sequence)
        assert(bytes == private[source] or bytes == public[source])
        devices.stats.last = bytes
        voice:direct(line, bytes, sequence, Game.voice.receiver(session().inbox.call))
    end
end
local playback, frankAudio, listen = endpoint(function() return a end, "b")
local remote, miraAudio, otherEnd = endpoint(function() return b end, "a")

local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local function connect(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end
a, b, bystander = connect("Frank"), connect("Mira"), connect("Paul")
local heard, overheard, afterCall = 0, 0, 0
local function room(id, gain, data, line)
    assert(id == b.id and gain > 0 and gain <= 1)
    if line == Protocol.phone then
        assert(data == public.a, "A private call reached the loudspeaker")
        overheard = overheard + 1
    else
        assert(not line and (data == public.b or data == nearby.b), "Private audio reached the room")
        if data == nearby.b then afterCall = afterCall + 1 else heard = heard + 1 end
    end
end

local function await(condition, phase)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        a:poll(listen)
        b:poll(otherEnd)
        bystander:poll(room)
        if condition() then return end
    until clock.now() >= deadline
    error("Phone timeout" .. (phase and " during " .. phase or ""))
end

-- A voice packet is unreliable even on loopback. Keep the two directions on the same 20 ms clock.
local function burst(packet)
    for sequence = 0, 3 do
        if packet.a then a:voice(packet.a, sequence) end
        b:voice(packet.b, sequence)
        local due = clock.now() + 0.020
        await(function() return clock.now() >= due end)
    end
end

local function converse(packet)
    local beforeA, beforeB = frankAudio.received, miraAudio.received
    burst(packet)
    await(function()
        return frankAudio.received >= beforeA + 2 and miraAudio.received >= beforeB + 2
            and frankAudio.last == packet.b and miraAudio.last == packet.a
            and (packet ~= public or heard >= 2 and overheard >= 2)
    end, packet == public and "speakerphone" or "private speech")
    assert(playback:playing(0) and remote:playing(0))
    assert(frankAudio.left == 0 and frankAudio.right > 0)
    if packet == public then
        assert(miraAudio.left == miraAudio.right and miraAudio.left > 0)
    else
        assert(miraAudio.left == 0 and miraAudio.right > 0)
    end
end

await(function() return a.count == 3 and b.count == 3 and bystander.count == 3 end)
local first, second = assert(a.inbox.number), assert(b.inbox.number)
assert(first ~= second)
a:action("app device 1")
a:action("app offer " .. b.id)
await(function() return b.inbox.invite and b.players[a.id].state.device == 1 end)
assert(b.inbox.invite.number == first and not a.inbox.contacts[second])
b:action("app agree " .. first)
await(function() return b.inbox.contacts[first] and a.inbox.contacts[second] end)
local frank, mira = b.inbox.contacts[first], a.inbox.contacts[second]
assert(frank.name == "Frank" and mira.name == "Mira")
a:action("app device 0")
a:action("travel:kap")
await(function() return a.players[a.id].z < -6500 and not b.players[a.id] end)
a:action("app text " .. second .. " " .. sms)
a:action("app pin " .. second)
bystander:action("app text 12 Fremder")
await(function() return #frank.history == 2 and #mira.history == 2 and bystander.inbox.alert end)
assert(frank.history[1].text == sms and frank.history[2].z < -6500 and frank.unread == 2)
assert(mira.history[1].me and not frank.history[1].me and mira.unread == 0)
assert(not next(bystander.inbox.contacts))

a:action("app call " .. second)
await(function() return b.inbox.call and a.inbox.call end)
local token = b.inbox.call.key
assert(b.inbox.call.state == "incoming" and not a:line())
b:action("app pick " .. token)
await(function() return a:line() and b:line() and bystander.players[b.id].state.device == 3 end)
assert(a:line() == token and b:line() == token)
converse(private)
assert(heard == 0 and overheard == 0)

-- Only the player who switches to loudspeaker lowers the phone and hears the call on both sides.
b:action("app speaker 1")
await(function() return b.inbox.call.speaker and bystander.players[b.id].state.device == 1 end)
assert(not a.inbox.call.speaker and a.players[a.id].state.device == 3)
converse(public)
assert(a.inbox.call.public)
b:action("app speaker 0")
await(function() return not b.inbox.call.speaker and bystander.players[b.id].state.device == 3 end)
local roomCount = heard + overheard
converse(private)
assert(heard + overheard == roomCount)
a:action("app speaker 1")
await(function() return a.inbox.call.speaker end)

b:action("app hang " .. token)
await(function() return not a:line() and not b:line() and not a.players[a.id].state.device end)
playback:update({}, a:line())
remote:update({}, b:line())
assert(not playback:playing(0) and not remote:playing(0))
local beforeA, beforeB = frankAudio.received, miraAudio.received
a:receive(Protocol.voice, Protocol.audio(private.b, token), listen)
b.host:send(1, Protocol.voice, false, Protocol.audio(private.b, token))
burst(nearby)
await(function() return afterCall >= 2 end, "speech after hangup")
assert(frankAudio.received == beforeA and miraAudio.received == beforeB)
b:action("app call " .. first)
await(function() return a.inbox.call and b.inbox.call end)
assert(a.inbox.call.key ~= token and not a.inbox.call.speaker)
a:action("app pick " .. a.inbox.call.key)
await(function() return a:line() and b:line() end)
b:close("Test")
await(function() return not a:line() and not mira.slot end)
b = connect("Clara")
await(function() return b.count == 3 and b.inbox.number end)
assert(second ~= b.inbox.number and not next(b.inbox.contacts))
a:action("app text " .. second .. " Zu spät")
await(function() return a.inbox.alert.detail == "Kontakt nicht erreichbar" end)
assert(not next(b.inbox.contacts) and heard + overheard == roomCount)
a:close("Test")
b:close("Test")
bystander:close("Test")
print("Three clients, mutual consent, SMS, pin, private audio and slot reuse passed")
