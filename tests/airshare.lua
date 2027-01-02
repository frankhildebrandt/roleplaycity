-- AirShare hands over the number and the name from the phone profile. The real name stays on the server.
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Board = require("games.linden.social.board")
local sim = Simulation.new(Game)
local inbox, wire = {}, {}
local service = Game.service.new(sim, function(id, data)
    wire[id][#wire[id] + 1] = data
    inbox[id]:receive(data)
end)
sim.service = service

local function join(id, name, real)
    local player = sim:join(id, name)
    player.characterName, player.x, player.z = real, id % 2, 5 + id / 2
    inbox[id], wire[id] = Game.inbox.new(), {}
    service:join(player)
    return player
end

local function send(player, data)
    sim.tick = sim.tick + 30
    service:receive(player, data)
end

local function swap(a, b)
    send(a, "offer " .. b.id)
    send(b, "agree " .. a.number)
end

local function heard(id, text)
    return table.concat(wire[id], "\n"):find(text, 1, true) ~= nil
end

local function named(player, other)
    return inbox[player.id].contacts[other.number].name
end

-- The role name is the default. A chosen name and an emptied one replace it everywhere outside the server.
local jonas, mira = join(1, "Konto1", "Klaas Thomsen"), join(2, "Konto2", "Mira West")
assert(inbox[1].profile == "Klaas Thomsen" and inbox[2].profile == "Mira West")
send(jonas, "profile   Jonas ")
send(mira, "profile ")
assert(inbox[1].profile == "Jonas" and inbox[2].profile == "")
send(jonas, "offer 2")
assert(inbox[2].invite.name == "Jonas")
send(mira, "agree " .. jonas.number)
assert(named(mira, jonas) == "Jonas" and named(jonas, mira) == mira.number)
send(jonas, "text " .. mira.number .. " Bis morgen")
send(jonas, "call " .. mira.number)
send(mira, "pick " .. inbox[2].call.key)
send(mira, "hang " .. inbox[2].call.key)
for _, text in ipairs({"Klaas", "Thomsen", "Konto1"}) do assert(not heard(2, text), text) end
for _, text in ipairs({"Mira", "West", "Konto2"}) do assert(not heard(1, text), text) end
assert(service.directory:called(jonas.number) == "Klaas Thomsen", "Files and registers keep the real name")

local ole = join(3, "Konto3", "Ole Petersen")
swap(jonas, ole)
assert(named(ole, jonas) == "Jonas" and named(jonas, ole) == "Ole Petersen")

-- A later change counts for the next exchange only.
send(jonas, "profile Joni")
assert(named(mira, jonas) == "Jonas" and named(ole, jonas) == "Jonas" and not heard(2, "Joni") and not heard(3, "Joni"))
local nele = join(4, "Konto4", "Nele Brandt")
send(jonas, "offer 4")
send(jonas, "profile Zu spät")
assert(inbox[4].invite.name == "Joni" and inbox[1].offered == "Joni", "The change comes too late for a running offer")
send(nele, "agree " .. jonas.number)
assert(named(nele, jonas) == "Joni" and not heard(4, "Zu spät"), "Both phones see the name of the invitation")

-- Whoever named a number keeps the own entry. A number that was only blocked takes the name.
send(ole, "save " .. jonas.number .. " Der aus dem Café")
send(jonas, "profile Jonas")
send(jonas, "forget " .. ole.number)
swap(jonas, ole)
assert(named(jonas, ole) == "Ole Petersen")
assert(named(ole, jonas) == "Der aus dem Café")
send(ole, "forget " .. jonas.number)
send(jonas, "forget " .. ole.number)
send(ole, "block " .. jonas.number .. " 1")
swap(jonas, ole)
assert(named(ole, jonas) == "Jonas" and not inbox[3].contacts[jonas.number].blocked)

-- Names that no phone can show change nothing.
for _, bad in ipairs({("x"):rep(33), "a\nb", "\255"}) do
    send(jonas, "profile " .. bad)
    assert(inbox[1].profile == "Jonas", bad)
end
assert(inbox[1].alert.detail == "Eingabe ungültig")
send(jonas, "profile " .. ("ä"):rep(32))
assert(inbox[1].profile == ("ä"):rep(32))

-- Whoever emptied the name also offers the number only.
send(mira, "offer 3")
assert(inbox[3].invite.name == mira.number and inbox[2].offered == "")
send(ole, "agree " .. mira.number)
assert(named(ole, mira) == mira.number and not inbox[2].offered)
for _, text in ipairs({"Mira", "West", "Konto2"}) do assert(not heard(3, text), text) end

-- An offer carries no name of its own.
send(mira, "forget " .. ole.number)
send(ole, "forget " .. mira.number)
send(mira, "offer 3 Mira")
assert(not inbox[3].invite)

-- Police, news and ads use the real name, whatever the profile says.
send(jonas, "profile Jonas")
assert(service.police:called(jonas) == "Klaas Thomsen")
for _, kind in ipairs({"news", "ads"}) do
    send(ole, "board " .. kind)
    sim.tick = sim.tick + Board.pause
    send(jonas, "write " .. kind .. " Gesucht: " .. kind)
    assert(inbox[3].boards[kind].list[1].name == "Klaas Thomsen", kind)
end

-- A new figure begins with its own role name, and the old entry is gone.
local former = jonas.number
sim:leave(1)
jonas = sim:join(1, "Konto1")
jonas.characterName, jonas.resetUsed = "Ada Falk", true
inbox[1], wire[1] = Game.inbox.new(), {}
service:join(jonas)
assert(jonas.number ~= former and inbox[1].profile == "Ada Falk" and not service.profile.names[former])
