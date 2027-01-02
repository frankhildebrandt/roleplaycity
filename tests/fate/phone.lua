-- What a death leaves of a phone: its conversations, mails and name stay with the dead, and the next figure gets none of it.
local Characters = require("games.linden.character.service")
local Holdings = require("tests.holdings")
local Scene = require("tests.fate.scene")
local s = Scene.new()
local f, sim = s.f, s.sim
local nora, emil = s.helper, s.patient
local service, phone = sim.service, f.inbox[2]

f:send(emil, "profile Möwe")
f:send(emil, "mail claim moewe")
f:send(nora, "text " .. emil.number .. " Bis morgen")
assert(phone.contacts[nora.number].history[1].text == "Bis morgen" and phone.profile == "Möwe" and phone.mail.address == "moewe")

local number = emil.number
s:shoot(emil)
s:consent(emil)
sim.tick = sim.tick + 10
assert(emil.dead and Characters.request(sim, emil, "depart") == "departed")
sim.tick = sim.tick + 10
assert(Characters.request(sim, sim.players[2], "start 41 " .. Holdings.basic(emil.state.look) .. " Mika Ost") == "saved")
local mika = sim.players[2]
assert(mika.number ~= number and phone.number == mika.number and not next(phone.contacts) and phone.profile == "Mika Ost")
assert(not phone.mail.address)

-- The old figure keeps its number, so nobody else gets it and its data can still be found for a deletion on request.
assert(service.directory.figures["Emil:0"].number == number and service.directory.figures["Emil:1"].number == mika.number)
assert(service.profile.names[number] == "Möwe" and service.mail.addresses[number] == "moewe")
assert(#service.messages.books[number][nora.number] == 1)

-- Nobody learns from the phone that somebody is dead, and nothing reaches the next figure.
sim.tick = sim.tick + 600
nora.credits = 6
f:send(nora, "text " .. number .. " Wo bleibst du?")
assert(#service.messages.books[number][nora.number] == 2 and f.inbox[1].contacts[number].history[2].text == "Wo bleibst du?")
assert(not next(phone.contacts) and not service.messages.books[mika.number])
