local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Ink = require("games.linden.tattoos.codec")
local Studios = require("games.linden.tattoos.studios")
local Symbols = require("games.linden.symbols")
local Save = require("games.linden.character.save")
local Inbox = require("games.linden.social.inbox")
local store = {records = {}}
function store:read(name) return self.records[name] end
function store:write(name, data)
    if self.failed or #data > 2048 then return false end
    self.records[name] = data
    return true
end
local clients = {}
local sim = Simulation.new(Game, store)
sim.service = Game.service.new(sim, function(id, data) clients[id]:receive(data) end)

local function join(id, name)
    local player = assert(sim:join(id, name))
    clients[id] = Inbox.new()
    Game.characters.join(player)
    sim.service:join(player)
    if not player.created then
        player.created, player.characterName, player.characterAge = true, name .. " West", 28
    end
    return player
end

local function edit(player, code, status)
    local owner = clients[player.id]
    owner.studio, sim.tick = nil, sim.tick + 31
    sim.service:receive(player, "ink " .. code)
    assert(owner.studio == status, tostring(owner.studio))
end

local function visit(player, id)
    local at = Studios.center(id)
    player.x, player.z, player.yaw, player.state.floor = at.x, at.z, at.yaw, at.floor
    assert(Studios.at(player) == id)
end

-- Every body region and every motif survives a profile and network round trip.
local designs = {}
assert(#Ink.regions == 48 and #Ink.motifs == 32)
for i = 1, #Ink.regions do
    designs[i] = {motif = 1+i%32, dye = 1+i%8, size = 1+i%9, angle = i%24, x = i%17, y = 16-i%17}
end
local all = Ink.encode(designs)
assert(#all == 336 and Ink.encode(Ink.decode(all)) == all and Ink.valid(""))
local first = all:sub(1,7)
assert(not Ink.valid(first .. first) and not Ink.valid(all .. first))
for pos, limit in ipairs({49, 33, 9, 10, 24, 17, 17}) do
    for _, bad in ipairs({Symbols[limit], " ", "!"}) do
        assert(not Ink.valid(first:sub(1,pos-1) .. bad .. first:sub(pos+1)))
    end
end

local actor = join(1, "Nora")
actor.state.walk = 4
local state = Game.state.encode(actor.state)
edit(actor, all, "denied")
visit(actor, 1)
edit(actor, first .. first, "invalid")
edit(actor, all, "saved")
assert(store.records.Nora:match("^linden5 %S+ (%S+) ") == all and clients[1].ink[1] == all)
assert(Game.state.encode(actor.state) == state)
join(2, "Emil")
assert(clients[2].ink[1] == all)
store.failed = true
edit(actor, first, "error")
assert(clients[2].ink[1] == all and actor.ink == all)
store.failed = false
sim:leave(actor.id)
assert(not clients[2].ink[1])
actor = join(1, "Nora")
assert(actor.ink == all and actor.state.walk == 4 and clients[2].ink[1] == all)
visit(actor, 2)
edit(actor, first, "saved")
assert(clients[2].ink[1] == first)
edit(actor, "", "saved")
assert(not clients[2].ink[1] and store.records.Nora:match("^linden5 %S+ %- "))
edit(actor, all, "saved")
actor.resetGranted = true
assert(Game.characters.request(sim, actor, "reset 30 " .. actor.state.look .. " Nele West") == "reset")
assert(not sim.players[1].ink and not clients[2].ink[1])
assert(not Save.restore(sim.world, Game.spawn(3, "Mira"), {}, "linden4 ....", Game.radius))
