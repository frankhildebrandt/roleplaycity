local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Scene = require("tests.gamemaster.scene")
local Roster = require("games.linden.jobs.roster")
-- The own figure stays exactly as it was, however the guest role ends.
local s = Scene.new()
local sim, store = s.sim, s.f.store
local me = s:player(1)
local look = Holdings.basic(s:player(2).state.look)
local role = "run role 64 " .. look .. " Jonte Ahlers"

-- A figure with everything that could get lost: money, bags, a contact, a shift, a hotline, a unit and a call sign.
local function serve()
    local rank = sim.world.jobs.ranks[5]
    sim.world.roster:assign(Roster.figure(s:player(1)), rank, "Test West", {name = "Amt", account = "Amt"})
    s:player(1).rank, s:player(1).state.duty = rank, rank:dress()
end
serve()
me.economy.cash, me.economy.bank = 12345, 678900
Kit.wear(me.economy, "back", Kit.fill("pack", {water = 3, bandage = 2}))
s:ask(1, "save " .. s:player(3).number .. " Ida")
s:ask(1, "desk 1")
s.f.sim.service:update()
s.f.sim.service.records.units:update()
s.f.sim.service.records.units:set(me, 3)
assert(me.hotline and me.unit and me.unit.state == 3)
s:ask(1, "text " .. s:player(3).number .. " Bis gleich")
local saved, number, hotline = assert(Game.profile.encode(me)), me.number, me.hotline

local function unchanged()
    local own = s:player(1)
    assert(not own.guest and own.name == "Test" and own.number == number)
    assert(Game.profile.encode(own) == saved and store:read("Test") == saved)
    assert(own.phone.contacts[s:player(3).number].name == "Ida", own.phone.contacts[s:player(3).number].name)
    assert(own.state.duty == me.state.duty and own.rank == me.rank)
    assert(s:inbox(1).contacts[s:player(3).number].history[1].text == "Bis gleich")
    return own
end

s:direct(role, "started")
local guest = s:player(1)
assert(guest.guest and guest ~= me and guest.name ~= "Test" and guest.account == "Test")
assert(guest.characterName == "Jonte Ahlers" and guest.characterAge == 64 and guest.state.look == look)
assert(guest.x == me.x and guest.z == me.z and guest.number ~= number and not guest.rank and not guest.state.duty)
assert(guest.economy.cash == 0 and guest.economy.bank == 0 and not next(guest.economy.pocket.slots))
assert(not next(guest.economy.worn.slots) and not next(guest.phone.contacts))
assert(#s:inbox(1).order == 0 and s:inbox(1).number == guest.number and s:inbox(1).direction)
assert(not store:read(guest.name) and store:read("Test") == saved)
local alias, other = guest.name, guest.number

-- The guest walks away, changes the clothes and calls with a name of its own. Nobody else may play the same role.
s:put(1, -60, 200)
local worn = Holdings.basic(s:player(3).state.look)
s.server.characters = Game.characters
s.server.host = {send = function() end}
s:ask(1, "view")
s.server:receive(1, 0, "ch:" .. worn)
assert(s:player(1).state.look == worn)
for _, request in ipairs({"reset 30 " .. look .. " Neu Anfang", "start 30 " .. look .. " Neu Anfang"}) do
    sim.tick = sim.tick + 10
    s.server:receive(1, 0, request)
    assert(s:player(1) == guest)
end
s:direct(role, "away")
s:grant(2, {gamemaster = true})
assert(s:ask(2, "direct run role 20 " .. look .. " Jonte Ahlers") == "taken")
assert(s:inbox(2).direction.running[1].by == me.characterName and not s:inbox(2).direction.running[1].key)
assert(s:ask(2, "direct stop role") == "gone")
s:direct("stop role", "ended")
local own = unchanged()
assert(own.x == me.x and own.z == me.z and own.hotline == hotline and own.unit.state == 3)
assert(not s:inbox(1).shelf and s:inbox(1).number == number)

-- The same role has the same number the next time, whoever plays it.
assert(s:ask(2, "direct " .. role) == "started" and s:player(2).name == alias and s:player(2).number == other)
assert(s:ask(2, "direct stop role") == "ended")

-- A lost connection, a stopped server and a crash all end at the last state of the own figure.
s:direct(role, "started")
s:rejoin(1)
assert(store:read("Test") == saved and not store:read(alias))
assert(s:player(1).name == "Test" and Game.profile.encode(s:player(1)) == saved)
s:direct(role, "started")
assert(sim:flush() and store:read("Test") == saved and not store:read(alias))
sim:expel(1, "Test")
assert(not s:player(1) and store:read("Test") == saved)
s:rejoin(1)
assert(Game.profile.encode(s:player(1)) == saved)
assert(not sim:join(6, "Test"), "The account stays reserved")

-- So it does during the role, even while nobody with this name seems to be there.
s:direct(role, "started")
assert(not sim:join(6, "Test"))
sim:expel(6, "Test")
s:direct("stop role", "ended")
assert(Game.profile.encode(s:player(1)) == saved)

-- Without the role of the team the guest role ends as well.
s:direct(role, "started")
s:grant(1, {})
assert(not s:player(1).guest and not s:inbox(1).direction and Game.profile.encode(s:player(1)) == saved)
s:grant(1, {gamemaster = true})

-- Nothing starts while it would cost the own figure something, or if its state cannot be saved.
local function refused(status, change, back)
    change(s:player(1))
    s:direct(role, status)
    assert(not s:player(1).guest)
    back(s:player(1))
end
refused("hurt", function(p) p.economy.rest = 5 end, function(p) p.economy.rest = 0 end)
for _, field in ipairs({"sitting", "car", "carry", "bed", "depth"}) do
    local before = s:player(1).state[field]
    refused("busy", function(p) p.state[field] = 1 end, function(p) p.state[field] = before end)
end
refused("busy", function(p) p.state.cuffs = 1 end, function(p) p.state.cuffs = nil end)
refused("vehicle", function(p) p.rental = {} end, function(p) p.rental = nil end)
refused("error", function(p) p.economy.cash = 1 store.failed = true end, function(p) p.economy.cash = 12345 store.failed = false end)
assert(Game.profile.encode(s:player(1)) == saved)
s:direct("run role 30 " .. look .. " Test West", "started")
s:direct("stop role", "ended")
