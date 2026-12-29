local Game = require("games.linden")
local World = require("engine.world")
local Fixture = require("tests.housing.fixture")
local Homes = require("games.linden.housing.homes")
local Housing = require("games.linden.housing.inbox")
local Inbox = require("games.linden.social.inbox")
local f, flat, inbox = Fixture.new(), Homes[1], Inbox.new()
local owner, guest, other = Housing.new(), Housing.new(), Housing.new()
local world = World.new(Game.layout)
Game.prepare(world)
local clients = {owner, guest, other}
function f.receive(id, payload) clients[id]:receive(payload) end
local a, b = f:join(1, "Nora"), f:join(2, "Emil")
f:join(3, "Mira")
f:at(a, 0, -1.32)
f:at(b, -1.28, -3.09)
f:send(a, flat, "rent", "rented")
assert(owner.homes.backbord.expires > 0 and guest.homes.backbord.expires == 0)
assert(owner.homes.bernstein.role == "free" and guest.homes.backbord.role == "occupied")
f:send(b, flat, "ring", "rang")
assert(#owner.homes.backbord.rings == 1 and #other.homes.backbord.rings == 0)
owner:sync(world, inbox)
assert(inbox.alert.app == "housing" and inbox.alert.detail == b.characterName .. " klingelt.")
inbox.alert = nil
owner:sync(world, inbox)
assert(not inbox.alert)
f:send(a, flat, "extend", "extended")
local ticket = owner.homes.backbord.rings[1].ticket
f:send(a, flat, "admit " .. ticket, "opened")
assert(#owner.homes.backbord.rings == 0 and guest.homes.backbord.role == "guest")
Fixture.connect(a, b)
f:send(a, flat, "grant " .. b.number, "granted")
assert(#owner.homes.backbord.keys == 1 and owner.homes.backbord.keys[1].name == b.characterName)
assert(guest.homes.backbord.role == "key" and #guest.homes.backbord.keys == 0 and #other.homes.backbord.keys == 0)
guest:sync(world, inbox, "housing")
assert(not inbox.alert)
f:at(a, -3.12, -3.05)
f:send(a, flat, "set 2 music", "placed")
f:send(a, flat, "set 3 lamp", "placed")
assert(#world.dynamic.moved == 0 and #f.world.dynamic.moved == 3)
local voice = {transmitting = function() end, playing = function() end, level = function() end}
local view = require("games.linden.view")
inbox.housing = other
local client = {hud = {}, game = Game, world = world, voice = voice, camera = {},
    session = {inbox = inbox, players = f.sim.players, id = 3}}
assert(view(client).inbox.housing == other)
assert(#world.dynamic.moved == 3 and world.dynamic.moved[1].piece == "music")

-- Ignore truncated, unrecognised and older snapshots. A replacement inbox must not retain old meshes.
local previous = other.homes.backbord
for _, bad in ipairs({"state backbord 0 free 0 -,-,-", "state backbord 7 owner 0 -,-,-",
    "state backbord 8 occupied 0 chair,,chair", "state backbord 9 free 0 chair,-,chair",
    "state backbord 8 occupied 0 chair,plant", "state backbord 7 occupied 0 -,-,broken",
    "state backbord 9999999999999 occupied 0 -,-,-", "state nowhere 6 owner 7 -,-,-", "note backbord unknown",
    "key backbord 1 Name", "ring backbord 2 Name", false}) do other:receive(bad) end
assert(other.homes.backbord == previous and #previous.keys == 0 and #previous.rings == 0)
inbox.housing = Housing.new()
inbox.housing:receive("unavailable")
view(client)
assert(not next(inbox.housing.homes) and #world.dynamic.moved == 0)
owner:sync(world, inbox)
assert(#world.dynamic.moved == 3)
f:send(a, flat, "quit", "released")
owner:sync(world, inbox)
assert(#world.dynamic.moved == 0 and guest.homes.backbord.role == "free")
print("PASS housing inbox, private notices, public furniture, invalid packets and scene reuse")
