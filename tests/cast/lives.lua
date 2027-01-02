local Game = require("games.linden")
local Kit = require("tests.luggage")
local Roster = require("games.linden.jobs.roster")
local Scene = require("tests.cast.scene")
-- Every figure has a life of its own, and nothing passes from one to another.
local s = Scene.new()
local sim, store = s.sim, s.f.store
local first = s:player(1)
first.economy.cash, first.economy.bank = 12345, 678900
Kit.wear(first.economy, "back", Kit.fill("pack", {water = 3}))
s:ask(1, "save " .. s:player(3).number .. " Ida")
local rank = sim.world.jobs.ranks[5]
sim.world.roster:assign(Roster.figure(first), rank, "Test West", {name = "Amt", account = "Amt"})
first.rank = rank
local saved, number = assert(Game.profile.encode(first)), first.number

-- The new figure goes through the registration, without the money everybody else starts with.
assert(s:figure("new") == nil)
local draft = s:player(1)
assert(not draft.created and draft.account == "Test" and draft.name ~= "Test" and draft.name:find("^neben%-%x+$"))
assert(store:read("Test") == saved and s:inbox(1).cast and s:figures() == "Test West*")
assert(s:figure("new") == "denied" and s:player(1) == draft)
local second = s:register("Mila Sand", 41)
assert(second.economy.cash == 0 and second.economy.bank == 0 and not next(second.economy.worn.slots))
assert(second.number ~= number and not next(second.phone.contacts) and not second.rank)
assert(s:inbox(1).number == second.number and not s:inbox(1).contacts[s:player(3).number])
assert(s:figures() == "Test West* [Mila Sand]")
s:put(1, -108, 130)
second.economy.cash = 55
s:ask(1, "save " .. s:player(2).number .. " Ben")
local other = assert(Game.profile.encode(second))

-- Back and forth, both stay as they were left.
for _ = 1, 3 do
    assert(s:figure("play 1") == nil)
    local me = s:player(1)
    assert(me.name == "Test" and me.number == number and Game.profile.encode(me) == saved)
    assert(me.rank == rank and me.phone.contacts[s:player(3).number].name == "Ida")
    assert(s:figures() == "[Test West*] Mila Sand" and store:read(second.name) == other)
    assert(s:figure("play 1") == "gone" and s:player(1) == me)
    assert(s:figure("play 2") == nil)
    me = s:player(1)
    assert(me.name == second.name and me.number == second.number and Game.profile.encode(me) == other)
    assert(me.characterAge == 41 and math.abs(me.x + 108) < 0.01 and math.abs(me.z - 130) < 0.01)
    assert(not me.rank and me.phone.contacts[s:player(2).number].name == "Ben")
    assert(store:read("Test") == saved and sim.count == 4)
end

-- Nobody else sees the connection: two figures of one account are two strangers with two numbers.
assert(s:ask(2, "save " .. number .. " Test") == nil and s:player(2).phone.contacts[number])

-- There is no end to them, and the list arrives in parts.
local cast = sim.service.cast
for i = 3, 230 do
    cast.accounts.Test[i] = {number = i, key = "neben-" .. i, name = ("Ü"):rep(28) .. " " .. i}
end
s:grant(1, {})
s.f.sent = {}
s:grant(1, {team = true})
assert(#s:heard(1, "figure more") == 3 and #s:inbox(1).cast.figures == 230)
for _, message in ipairs(s:heard(1, "figure more")) do assert(#message < 14000) end
assert(s:figure("new") == nil and s:player(1).name ~= second.name)
