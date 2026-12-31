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
local wire = opus.Encoder.new():encode(require("tests.signal").frame(27))
local devices = require("tests.devices").new(49)
-- Each end owns its decoder even when both directions use the same packet number.
local function endpoint(session)
    local voice = Voice.new(devices)
    return voice, function(id, gain, bytes, line, sequence)
        assert(bytes == wire and id == 0 and gain == 1 and line and sequence)
        voice:direct(line, bytes, sequence, Game.voice.receiver(session().inbox.call))
    end
end
local a, b, bystander
local playback, listen = endpoint(function() return a end)
local remote, otherEnd = endpoint(function() return b end)

local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local function connect(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end
a, b, bystander = connect("Frank"), connect("Mira"), connect("Paul")
local heard, leaked, overheard = 0, 0, 0
local function room(id, gain, data, line)
    assert(data == wire)
    if line == Protocol.phone then
        assert(id == b.id and gain > 0 and gain <= 1)
        overheard = overheard + 1
    elseif line then leaked = leaked + 1 else heard = heard + 1 end
end

local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        a:poll(listen)
        b:poll(otherEnd)
        bystander:poll(room)
        if condition() then return end
    until clock.now() >= deadline
    error("Phone timeout")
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
a:voice(wire, 47)
b:voice(wire, 47)
await(function() return devices.stats.received == 2 end)
assert(playback:playing(0) and remote:playing(0) and devices.stats.left == 0 and devices.stats.right > 0 and heard == 0 and leaked == 0)

-- Only the player who switches to loudspeaker lowers the phone and hears the call on both sides.
b:action("app speaker 1")
await(function() return b.inbox.call.speaker and bystander.players[b.id].state.device == 1 end)
assert(not a.inbox.call.speaker and a.players[a.id].state.device == 3)
remote:direct(token, wire, 48, Game.voice.receiver(b.inbox.call))
assert(devices.stats.left == devices.stats.right and devices.stats.left > 0)
a:voice(wire, 0)
await(function() return overheard == 1 end)
b:voice(wire, 0)
await(function() return heard == 1 end)
assert(a.inbox.call.public and leaked == 0)
b:action("app speaker 0")
await(function() return not b.inbox.call.speaker and bystander.players[b.id].state.device == 3 end)
a:voice(wire, 0)
b:voice(wire, 0)
await(function() return devices.stats.received == 7 end)
assert(heard == 1 and overheard == 1 and leaked == 0)
a:action("app speaker 1")
await(function() return a.inbox.call.speaker end)

b:action("app hang " .. token)
await(function() return not a:line() and not b:line() and not a.players[a.id].state.device end)
playback:update({}, a:line())
remote:update({}, b:line())
assert(not playback:playing(0) and not remote:playing(0))
a:receive(Protocol.voice, Protocol.audio(wire, token), listen)
b.host:send(1, Protocol.voice, false, Protocol.audio(wire, token))
b:voice(wire)
await(function() return heard == 2 end)
assert(devices.stats.received == 7 and leaked == 0)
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
assert(not next(b.inbox.contacts) and heard == 2 and leaked == 0)
a:close("Test")
b:close("Test")
bystander:close("Test")
print("Three clients, mutual consent, SMS, pin, private audio and slot reuse passed")
