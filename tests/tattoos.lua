local Holdings = require("tests.holdings")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Ink = require("games.linden.tattoos.codec")
local Studios = require("games.linden.tattoos.studios")
local Symbols = require("games.linden.symbols")
local Save = require("games.linden.character.save")
local Inbox = require("games.linden.social.inbox")
local Profiles = require("engine.profiles")
local Layer = require("games.linden.tattoos.layer")
local Catalog = require("games.linden.tattoos.catalog")
local Look = require("games.linden.character.look")
local Journal = require("games.linden.tattoos.journal")
local ready = require("tests.ink_ready")
local temp = os.tmpname()
assert(os.remove(temp) and os.ensureDirectory(temp))
local store = Profiles.new(temp)
function store:path(name) return temp .. "." .. name end
function store:write(name, data)
    if self.failed then return false end
    return Profiles.write(self, name, data)
end
local clients, messages = {}, 0
local sim = Simulation.new(Game, store)
sim.service = Game.service.new(sim, function(id, data)
    local long = data:sub(1,5) == "inkp " or data:sub(1,6) == "rates\n"
    assert(#data+4 <= (long and 1152 or 420), #data)
    clients[id]:receive(data)
    messages = messages+1
end)

local function join(id, name)
    local player = assert(sim:join(id, name))
    clients[id] = Inbox.new()
    Game.characters.join(player)
    sim.service:join(player)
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

local old = Game.spawn(1, "Nora")
old.state.walk, old.ink = 4, all
old.created, old.characterAge, old.characterName = true, 28, "Nora West"
assert(store:write(old.name, Save.encode(old)))
local actor, peer = join(1, old.name), join(2, "Emil")
local function design(player)
    return Layer.encode({body=Look.decode(player.state.look).body, face=209, u=1441, v=101,
        motif=64, dye=10, size=121, angle=359})
end
local function request(player, site)
    local book = player.book
    return book.token .. " " .. book.count .. " " .. (site and site .. " " .. design(player) or "erase ALL")
end
local state = Game.state.encode(actor.state)
assert(actor.book.base == all and clients[1].ink[1].base == all)
edit(actor, request(actor,1), "denied")
visit(actor,1)
edit(actor, all, "invalid")
edit(actor, "", "invalid")
edit(actor, request(actor), "denied")
edit(actor, request(actor,2), "denied")
edit(peer, request(peer,1), "denied")
for _, key in ipairs({"duty","sitting","ragdoll","activity","lift","carry","climb","bed","car","floor"}) do
    local prev = actor.state[key]
    actor.state[key] = 1
    edit(actor, request(actor,1), "denied")
    actor.state[key] = prev
end
local fresh = request(actor,1)
edit(actor, fresh:sub(1,-2) .. "!", "invalid")
edit(actor, fresh .. design(actor):sub(1,-2), "invalid")
edit(actor, fresh .. design(actor):sub(1,-2) .. "!", "invalid")
edit(actor, fresh .. design(actor):rep(24), "invalid")
local swapped = Look.decode(actor.state.look)
swapped.body = 3-swapped.body
local beforeLook = actor.state.look
actor.state.look = Look.encode(swapped)
edit(actor, fresh, "invalid")
actor.state.look = beforeLook
local firstRequest = request(actor,1)
edit(actor, firstRequest, "saved")
assert(Game.state.encode(actor.state) == state)
assert(actor.book.count == 1 and clients[1].ink[1].count == 1)
sim.service:receive(actor,"ink " .. firstRequest)
assert(clients[1].studio == "busy")
edit(actor, firstRequest, "stale")
local before = store:read(actor.name)
store.failed = true
edit(actor, request(actor,1), "error")
assert(store:read(actor.name) == before and actor.book.count == 1)
store.failed = false
sim.service:update()
assert(not clients[2].ink[1])
visit(peer, 1)
peer.x = peer.x+1
sim.service:update()
assert(ready(clients[2], 1).count == 1)
local idle = messages
for i = 1, 200 do sim.service:update() end
assert(idle == messages)
sim:leave(1)
assert(not clients[2].ink[1])
local stale = actor
actor = join(1, "Nora")
assert(actor.book.count == 1 and actor.book.base == all and actor.state.walk == 4)
visit(actor,2)
sim.service:receive(stale, "ink " .. request(stale,1))
edit(actor, firstRequest, "stale")
edit(actor, request(actor,2), "saved")
assert(actor.book.count == 2 and #actor.ink == #all+23)

-- Seed a long journal without thousands of filesystem checkpoints or real connections.
local data = design(actor)
for i = 1, 10001 do assert(Journal.commit(nil, actor, data)) end
local file = store:path(actor.name) .. ".ink"
local writer = assert(io.open(file, "wb"))
assert(writer:write(table.concat(actor.book.pages)) and writer:close())
sim:leave(1)
actor = join(1, "Nora")
assert(actor.book.count == 10003 and not clients[1].ink[1])
local ticks = 0
while clients[1].streams[1].loaded < 10003 and ticks < 75 do
    sim.service:update()
    ticks = ticks + 1
end
print(("10003 layers: %.1f seconds at 10 Hz"):format(ticks/10))
assert(ticks == 70 and ready(clients[1], 1).count == 10003)
assert(#actor.ink == #all+23 and #Game.state.encode(actor.state) == #state)
assert(not clients[2].ink[1])
visit(peer,2)
sim.service:update()
assert(not clients[2].ink[1])
visit(peer,1)
sim.service:update()
assert(not clients[2].streams[1])
peer.created, peer.characterAge, peer.characterName = true, 31, "Emil West"
edit(peer, request(peer,1), "saved")
actor.x, actor.z = -140, -124
assert(Studios.clinic(actor) and not sim.world:blocked(actor.x, actor.z, Game.radius))
local erase = request(actor)
actor.z = -122
edit(actor, erase, "denied")
actor.z = -124
edit(actor, erase:gsub(" ALL"," 1"), "invalid")
edit(actor, request(actor,1), "denied")
actor.state.sitting = true
edit(actor, erase, "denied")
actor.state.sitting = false
store.failed = true
edit(actor, erase, "error")
store.failed = false
assert(actor.book.count == 10003 and clients[1].ink[1].count == 10003)
edit(actor, erase, "saved")
assert(not actor.ink and clients[1].ink[1].count == 0 and not io.open(file))
assert(peer.book.count == 1)
edit(actor, erase, "stale")
sim:leave(1)
actor = join(1, "Nora")
assert(not actor.ink)
visit(actor,1)
edit(actor, request(actor,1), "saved")
local reset = "reset 30 " .. Holdings.basic(actor.state.look) .. " Nele West"
assert(Game.characters.request(sim, actor, reset) == "denied")
sim.tick, actor.resetGranted, store.failed = sim.tick+8, true, true
assert(Game.characters.request(sim, actor, reset) == "error" and actor.book.count == 1)
sim.tick, store.failed = sim.tick+8, false
assert(Game.characters.request(sim, actor, reset) == "reset")
assert(not sim.players[1].ink and clients[1].ink[1].count == 0 and not io.open(file))
sim:leave(1)

-- Reopen journals from 1a722853 (296) and 577d43da (308) before extending them.
local released = {
    [296] = {0x34f9817a, 0x5b06851a},
    [308] = {0x1074b4a1, 0x0792b99d},
}
for body, name in ipairs({"Otto", "Jule"}) do
    local original, look = Game.spawn(1, name), Look.neutral()
    look.body = body
    original.state.look, original.ink = Look.encode(look), all
    original.created, original.characterAge, original.characterName = true, 28, name .. " West"
    assert(store:write(name, Save.encode(original)))
    local buyer, expected = join(1, name), {}
    visit(buyer, body)
    visit(peer, body)
    peer.x = peer.x+1
    for id = 265, 380 do
        local layer = Layer.encode({body=body, face=body == 1 and 41051 or 41451, u=274, v=3203,
            motif=id, size=Catalog.sizes[id], angle=id%360, dye=1+id%10, strength=5+5*(id%20)})
        expected[#expected+1] = layer
        local action = buyer.book.token .. " " .. buyer.book.count .. " " .. body .. " " .. layer
        edit(buyer, action, "saved")
        if released[id] then
            assert(buyer.book.sum == released[id][body])
            edit(buyer, action, "stale")
            sim:leave(1)
            buyer = join(1, name)
            assert(buyer.book.base == all and table.concat(buyer.book.pages) == table.concat(expected))
            visit(buyer, body)
        end
        if id == 380 then edit(buyer, action, "stale") end
    end
    sim.service:update()
    local visible = ready(clients[2], 1)
    assert(visible.base == all and visible.count == 116 and clients[2].streams[1].check == buyer.book.sum)
    sim:leave(1)
    local restored = join(1, name).book
    assert(restored.base == all and table.concat(restored.pages) == table.concat(expected))
    sim:leave(1)
    assert(os.remove(store:path(name) .. ".ink") and os.remove(store:path(name)))
end
-- Set several stencils at once. They fill the open page, cross its border and survive a reload in order.
do
    local original, look = Game.spawn(1, "Ida"), Look.neutral()
    original.state.look = Look.encode(look)
    original.created, original.characterAge, original.characterName = true, 28, "Ida West"
    assert(store:write("Ida", Save.encode(original)))
    local buyer, expected = join(1, "Ida"), {}
    visit(buyer, 1)
    visit(peer, 1)
    peer.x = peer.x+1
    for round, amount in ipairs({1, 20, 24, 3, 24}) do
        local layers = {}
        for i = 1, amount do
            layers[i] = Layer.encode({body=look.body, face=209+round, u=100*i, v=101, motif=320+i, dye=10, size=100+i, angle=i})
        end
        local data = table.concat(layers)
        expected[round] = data
        local action = buyer.book.token .. " " .. buyer.book.count .. " 1 " .. data
        assert(#action+8 <= 420)
        store.failed = true
        edit(buyer, action, "error")
        store.failed = false
        edit(buyer, action, "saved")
        edit(buyer, action, "stale")
    end
    local whole = table.concat(expected)
    assert(buyer.book.count == 72 and #buyer.book.pages == 3 and table.concat(buyer.book.pages) == whole)
    assert(buyer.book.sum == Layer.check(Layer.initial, whole) and buyer.book.checks[3] == buyer.book.sum)
    for i = 1, 3 do assert(buyer.book.checks[i] == Layer.check(Layer.initial, whole:sub(1, i*24*14))) end
    for i = 1, 5 do sim.service:update() end
    assert(ready(clients[2], 1).count == 72 and clients[2].streams[1].check == buyer.book.sum)
    sim:leave(1)
    local restored = join(1, "Ida").book
    assert(restored.count == 72 and table.concat(restored.pages) == whole)
    sim:leave(1)
    assert(os.remove(store:path("Ida") .. ".ink") and os.remove(store:path("Ida")))
end
sim:leave(2)
local other = store:path("Emil") .. ".ink"
for _, bad in ipairs({"", data:sub(1,-2), data:sub(1,-2).."Z", string.rep("!",#data)}) do
    local f = assert(io.open(other, "wb"))
    assert(f:write(bad) and f:close())
    assert(not sim:join(1,"Emil"))
end
assert(os.remove(other) and os.remove(store:path("Nora")) and os.remove(store:path("Emil")))
os.remove(temp)
assert(not Save.restore(sim.world, Game.spawn(3, "Mira"), {}, "linden4 ....", Game.radius))
require("tests.tattoo_catalog")
require("tests.tattoo_stream")
require("tests.tattoo_fitting")
