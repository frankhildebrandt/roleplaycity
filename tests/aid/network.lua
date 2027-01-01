-- Two clients over a real connection: F at somebody unconscious, the findings, the pose and the revival.
local Wounds = require("games.linden.combat.wounds")
local Kit = require("tests.luggage")
local admit = require("tests.admit")
local server, connect, await = require("tests.loopback")()
local a, b = connect("Nora"), connect("Emil")

await(function() return a.count == 2 and b.count == 2 end, "both clients see each other")
local medic, patient = admit(server, a, "Nora", 80), admit(server, b, "Emil", 79)
medic.economy.pocket, medic.state.duty = Kit.fill("pocket", {defi = 1}), 8
for _ = 1, 2 do Wounds.inflict(server.sim.service, patient, 50, "shot") end
await(function() return b.inbox.paused and b.inbox.rise and a.players[b.id].state.ragdoll end, "the collapse")
a:action("app aid look " .. b.id)
await(function() return a.inbox.aid and b.players[a.id].state.tend == 1 end, "the kneeling medic")
await(function() return a.inbox.findings end, "the findings")
assert(a.inbox.findings.cause == "wound" and a.inbox.findings.shot == 2 and not b.inbox.findings)
a:action("app aid do defi " .. b.id)
await(function() return b.inbox.aid and b.inbox.aid.patient end, "the message to the patient")
await(function() return not b.inbox.paused and not a.players[b.id].state.ragdoll end, "the revival", 11)
await(function() return not a.inbox.aid and not b.players[a.id].state.tend end, "the end of the measure")
assert(patient.economy.rest == 0 and patient.wounds == Wounds.severe and Kit.count(medic.economy.pocket, "defi") == 1)
b:close("Test complete")
a:close("Test complete")
