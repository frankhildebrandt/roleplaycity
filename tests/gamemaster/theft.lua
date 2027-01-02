local Alias = require("games.linden.cast.alias")
local Bags = require("games.linden.economy.bags")
local Condition = require("games.linden.replication.condition")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Homes = require("games.linden.tenancy.inbox")
local Kit = require("tests.luggage")
local Requests = require("tests.fuzz.requests")
local Scene = require("tests.gamemaster.scene")
local Stock = require("games.linden.klint.homes.stock")
local Tuning = require("games.linden.vehicles.tuning")
-- Nothing of value gets into a guest role or out of it, whatever the guest and the people around it ask for.
math.randomseed(162)
local s = Scene.new()
local sim, crowd = s.sim, s.sim.players
for id = 2, 4 do s:put(id, -107, 78 + id) end
s.server.characters, s.server.host = Game.characters, {send = function() end, disconnect = function() end}
for id = 1, 4 do
    crowd[id].economy.cash, crowd[id].economy.bank = 500000, 5000000
    Kit.wear(crowd[id].economy, "back", Kit.fill("pack", {water = 3, bread = 3, bandage = 2}))
end
s:grant(1, {gamemaster = true, leadership = true, moderation = true})
assert(s:inbox(1).admin)

-- Ben gives a car away. The offer to the own figure ends with the role, and the guest gets none.
local deed = sim.world.deeds:issue("Ben:0", 2, Tuning.stock, Condition.new, "osttor")
Stock.all()
local lease = sim.world.leases:sign("Ben:0", select(2, next(Stock.units)), math.floor(clock.unix()))
local function offer(peer)
    s:ask(2, "save " .. peer.number .. " Bekannt")
    s:ask(2, ("deal offer %s 0 %s"):format(peer.number, deed.plate))
    return crowd[2].deal
end
s:ask(1, "save " .. crowd[2].number .. " Ben")
assert(offer(crowd[1]) and crowd[1].bid and s:inbox(1).cars.bid)
s:direct("run role 40 " .. Holdings.basic(crowd[2].state.look) .. " Jonte Ahlers", "started")
assert(not crowd[2].deal and not s:inbox(1).cars.bid)
assert(not offer(crowd[1]) and not crowd[1].bid and s:inbox(2).cars.reply)
s:ask(2, ("homes lend %s %s"):format(lease.unit, crowd[1].number))
assert(s:inbox(2).homes.reply.reason == Homes.reasons.near and not next(lease.keys), "A guest gets no key to a flat")
assert(not s:inbox(1).admin, "The admin tools stay with the own figure")
local own = s.f.store:read("Test")

local function owns(player)
    local e, goods = player.economy, 0
    for _, bag in ipairs({e.pocket, e.worn}) do Bags.each(bag, function() goods = goods + 1 end) end
    return e.cash + e.bank + goods
end

local function check(request)
    local guest = crowd[1]
    assert(guest.guest and owns(guest) == 0, request)
    assert(not guest.rank and not guest.rental and not guest.jobCar and not guest.admin, request)
    assert(s.f.store:read("Test") == own and not s.f.store:read(guest.name), request)
    assert(not sim.world.leases.tenants[guest.name .. ":0"] and not lease.keys[guest.name .. ":0"], request)
    for _, entry in pairs(sim.world.deeds.plates) do assert(not Alias.isRole(entry.owner), request) end
    for _, car in ipairs(sim.world.vehicles.list) do
        assert(not (car.keys and car.keys[guest.number]) and car.owner ~= guest.number, request)
    end
end

for _, request in ipairs({"admin cash 0 50000", "admin vehicle 1", "admin immortal 1", "admin flight fly", "admin view"}) do
    assert(s:ask(1, request) == nil and #s:heard(1, "admin") == 0)
    check(request)
end

-- Somebody hands over money, goods and a number on purpose.
local ben = crowd[2]
local cash, pack = ben.economy.cash, Kit.worn(ben.economy, "back")
local function pay(verb, peer)
    s:ask(2, "save " .. peer.number .. " Bekannt")
    s:ask(2, ("econ %d %s %s 500"):format(ben.economy.revision, verb, peer.number))
    return s:inbox(2).economy.status
end
for _, verb in ipairs({"give", "wire"}) do assert(pay(verb, crowd[1]) == "error", verb) end
assert(ben.economy.cash == cash and Kit.worn(ben.economy, "back") == pack)
check("give")
assert(pay("give", crowd[3]) == "paid" and ben.economy.cash == cash - 500, "Two ordinary figures may do this")

for round = 1, 3000 do
    local id = round % 4 == 0 and 2 or 1
    local player = crowd[id]
    player.credits, player.tradeCredits, player.aidCredits = 6, 5, 4
    player.nextAction, player.nextEdit, player.nextPost, player.nextCase = 0, 0, 0, 0
    local request = Requests[math.random(4) == 1 and "action" or "service"](crowd, player)
    sim.tick = sim.tick + 15
    if request:sub(1, 10) ~= "app direct" then s.server:receive(id, 0, request) end
    if round % 50 == 0 then
        for _ = 1, 10 do sim:step() end
        for other = 1, 4 do s:put(other, -108 + 2 * (other % 2), 79 + other) end
    end
    check(request)
end
for _, list in ipairs({sim.world.roster.list, sim.world.roster.extras}) do
    for figure in pairs(list) do assert(not Alias.isRole(figure), figure) end
end
