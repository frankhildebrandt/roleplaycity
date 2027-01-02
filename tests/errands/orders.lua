-- Take parcels from the board, bring them to their recipients and get paid once, alone and together.
local Board = require("games.linden.errands.board")
local Carried = require("games.linden.economy.carried")
local Errands = require("games.linden.errands.service")
local Goals = require("games.linden.errands.goals")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Scene = require("tests.errands.scene")
local Terms = require("games.linden.errands.terms")
local shift = require("tests.shift")

local s = Scene.new()
local f, sim, world = s.f, s.f.sim, s.f.sim.world
local nora, inbox = f:join(1, "Nora")
local emil, other = f:join(2, "Emil")

-- The work pays more than waiting for the basic pay, and only as often as somebody really walks.
assert(Terms.most * Terms.pay > Money.salary and Terms.time == Money.interval)
assert(Goods.parcel.index == 49 and Goods.parcel.price == 0)

-- The board stands free, and every recipient can be reached and is far away from it.
assert(world:blocked(Board.x, Board.z, 0.1) and not world:blocked(Board.x, Board.z + 1.2, 0.32))
for _, goal in ipairs(Goals) do
    s:visit(nora, goal.id)
    assert((goal.x - Board.x)^2 + (goal.z - Board.z)^2 > 700^2, goal.id)
end

-- The police takes parcels anywhere along its desk, and the workshop at the counter inside, behind its front door.
s:visit(nora, "kcpd", -2.6)
s:visit(nora, "kcpd", 2.6)
local workshop = require("games.linden.klint.motors.sites")[6]
assert(Goals.tiefgang.z < workshop.z + workshop.front - 2 and world:blocked(Goals.tiefgang.x, Goals.tiefgang.z, 0.1))

-- Nothing comes from afar, without a parcel or for a made up recipient.
s:ask(nora, "take kcpd", "refused far")
s:ask(nora, "deliver", "refused recipient")
s:ask(nora, "look", "refused far")
s:board(nora)
s:ask(nora, "look", "offers 3 ")
s:ask(nora, "take at", "refused invalid")

-- Only what hangs on the board can be taken, and only after a look at it.
local offered = {}
for _, offer in ipairs(inbox.errands.offers) do offered[offer.goal.id] = true end
for _, goal in ipairs(Goals) do
    if not offered[goal.id] then s:ask(nora, "take " .. goal.id, "refused gone") end
end
assert(not next(sim.service.errands.open))
s:board(emil)
s:ask(emil, "take " .. inbox.errands.offers[1].goal.id, "refused gone")
assert(not next(sim.service.errands.open))

-- What others took in the meantime stays, until the next look brings a new list.
local first = inbox.errands.offers[1].goal.id
sim.service.errands.served = {[first] = 5}
s:ask(nora, "take " .. first, "taken " .. first)
s:ask(nora, "back", "offers")
s:ask(nora, "take " .. first, "refused gone")
assert(inbox.errands.reply.reason:find("nicht mehr") and #inbox.errands.offers == 4)
sim.service.errands.served = {}
s:ask(nora, "take", "refused invalid")
s:ask(nora, "steal kcpd", "refused invalid")
s:ask(nora, "back", "refused missing")

-- A failed save hands out nothing and leaves no order behind.
local before = Record.encode(nora.economy)
f.store.failed = true
s:take(nora, "kcpd", "refused error")
f.store.failed = false
assert(Record.encode(nora.economy) == before and not next(sim.service.errands.open))

-- Two hands hold two parcels, the third needs a backpack.
s:take(nora, "kcpd", "taken kcpd")
s:take(nora, "kcpd", "taken kcpd")
s:take(nora, "klinthospital", "refused hands")
assert(inbox.errands.carried.kcpd == 2 and #inbox.errands.goals == 1)
Kit.wear(nora.economy, "back", Kit.pack(nora.economy, {}))
s:take(nora, "klinthospital", "taken klinthospital")
s:take(nora, "klinthospital", "refused quota")
assert(Scene.count(nora.economy) == 3 and inbox.errands.offers.left == 0)

-- No fast way with a parcel, not even inside the backpack.
local x, z = nora.x, nora.z
assert(not sim:action(nora, "travel:klintkcpd") and nora.x == x and nora.z == z)
assert(f.sent[#f.sent][2] == "errand refused travel")
local Routes = require("games.linden.klint.transit.routes")
local destination, sent = Routes.destination, #f.sent
Routes.destination = function() return {arrival = {x = x + 500, z = z}} end
assert(not sim:action(nora, "bus:somewhere") and nora.x == x and f.sent[sent + 1][2] == "errand refused travel")
Routes.destination = destination
assert(Errands.holds(world, nora))
assert(inbox.alert.title == "Mit Paket zu Fuß oder im Auto" and inbox.alert.detail:find("Brett zurück"))
assert(not Errands.holds(world, emil))

-- Nobody else pays for it, a failed save pays nothing, and then the right desk pays exactly once.
local cash = nora.economy.cash
s:visit(nora, "threetides")
s:ask(nora, "deliver", "refused recipient")
s:visit(nora, "kcpd")
f.store.failed = true
s:ask(nora, "deliver", "refused error")
f.store.failed = false
assert(nora.economy.cash == cash and Scene.count(nora.economy) == 3)
s:ask(nora, "deliver", "paid kcpd 2 " .. 2 * Terms.pay)
assert(nora.economy.cash == cash + 2 * Terms.pay and Scene.count(nora.economy) == 1)
assert(not inbox.errands.carried.kcpd and inbox.errands.carried.klinthospital == 1)
s:ask(nora, "deliver", "refused recipient")
assert(nora.economy.cash == cash + 2 * Terms.pay)

-- Together: one takes the parcel, lays it down, the other picks it up and brings it in. Only that one gets paid.
local spot = {x = 84, z = 13044}
s:put(nora, spot.x, spot.z)
f:action(nora, "lay " .. Kit.at(Kit.worn(nora.economy, "back"), "parcel"), "laid")
s:pass()
assert(#inbox.errands.goals == 0 and s:total() == 1)
s:put(emil, nora.x, nora.z)
local key = next(sim.service.errands.open)
f:action(emil, "lift " .. key .. " worn 0", "lifted")
s:pass()
assert(other.errands.carried.klinthospital == 1)
local mine, theirs = nora.economy.cash, emil.economy.cash
s:visit(emil, "klinthospital")
s:visit(nora, "klinthospital")
s:ask(nora, "deliver", "refused recipient")
s:ask(emil, "deliver", "paid klinthospital 1")
assert(nora.economy.cash == mine and emil.economy.cash == theirs + Terms.pay)
assert(s:total() == 0 and not next(sim.service.errands.open))

-- Three parcels were handed out, so the board has nothing more for half an hour. A new connection changes nothing.
s:board(nora)
s:take(nora, "kcpd", "refused quota")
sim:leave(nora.id)
nora, inbox = f:join(1, "Nora")
s:board(nora)
s:take(nora, "kcpd", "refused quota")
s:pass(Terms.time)
s:take(nora, "kcpd", "taken kcpd")

-- Bringing it back pays nothing, and the parcel does not count. That works at the board only.
cash = nora.economy.cash
s:visit(nora, "kcpd")
s:ask(nora, "back", "refused far")
s:board(nora)
s:ask(nora, "back", "offers 3 ")
assert(nora.economy.cash == cash and s:total() == 0 and not next(sim.service.errands.open))

-- A full purse keeps the parcel instead of losing it.
s:take(nora, "kcpd", "taken kcpd")
nora.economy.cash = Money.limit
s:visit(nora, "kcpd")
s:ask(nora, "deliver", "refused limit")
assert(Scene.count(nora.economy) == 1)
nora.economy.cash = 0
s:ask(nora, "deliver", "paid kcpd 1")

-- No hand over from a car, and nothing at all with cuffs on.
s:board(nora)
s:take(nora, "kcpd", "taken kcpd")
s:visit(nora, "kcpd")
nora.state.cuffs = 1
s:ask(nora, "deliver", "refused cuffed")
nora.state.cuffs, nora.state.car = nil, 1
s:ask(nora, "deliver", "refused busy")
s:board(nora)
s:ask(nora, "take kcpd", "refused")
s:ask(nora, "back", "refused")
nora.state.car = nil
s:visit(nora, "kcpd")
-- A phone call is fine.
nora.state.device = 3
s:ask(nora, "deliver", "paid kcpd 1")

-- Nothing fits into a parcel and no pawnshop takes it.
assert(not Carried.find(nora.economy, "parcel"))
local parcel = require("games.linden.economy.bags").new("parcel")
assert(not require("games.linden.economy.bags").accepts(parcel, "water", 1))
assert(require("games.linden.economy.pawn").price("parcel") == 0)

-- Stations with a crew come first, then places with people, then whoever has waited longest. The crew hears of it.
local function offers(p)
    s:board(p)
    s:ask(p, "look", "offers")
    return f.inbox[p.id].errands.offers
end
s:visit(emil, "velvetfinch")
assert(offers(nora)[1].goal.id == "velvetfinch" and not offers(nora)[1].crew)
shift(emil, 6, world.jobs)
assert(not offers(nora)[1].crew)
s:pass(Terms.time)

-- Nobody is there to hear of the first parcel, so the next one is still announced.
s:take(nora, "klinthospital", "taken klinthospital")
s:ask(nora, "back", "offers")
s:visit(emil, "klinthospital")
local list = offers(nora)
assert(list[1].goal.id == "klinthospital" and list[1].crew)
s:take(nora, "klinthospital", "taken klinthospital")
assert(f.inbox[emil.id].alert.detail:find("auf dem Weg"))
local function calls()
    local count = 0
    for _, entry in ipairs(f.sent) do if entry[1] == emil.id and entry[2]:find("^errand coming") then count = count + 1 end end
    return count
end
local heard = calls()
for _ = 1, 3 do
    s:ask(nora, "back", "offers")
    s:take(nora, "klinthospital", "taken klinthospital")
end
assert(calls() == heard)
s:ask(nora, "back", "offers")
s:pass(300)
s:take(nora, "klinthospital", "taken klinthospital")
assert(calls() == heard + 1)
s:ask(nora, "back", "offers")

-- Nothing goes to a station whose front door is locked, even with a crew.
for _, goal in ipairs({Goals.kcpd, Goals.klinthospital, Goals.tiefgang}) do
    local lock
    for _, door in ipairs(world.objects.klintDoors) do
        if (door.floor or 0) == 0 and (door.x - goal.front.x)^2 + (door.z - goal.front.z)^2 < 0.25 then lock = door.lockId end
    end
    sim.service.errands.served = {klintmorrow = 9, threetides = 9, rubyrooms = 9, aftercut = 9, velvetfinch = 9}
    local function listed()
        for _, offer in ipairs(offers(nora)) do if offer.goal == goal then return true end end
    end
    assert(listed(), goal.id)
    world.open[assert(lock, goal.id)] = true
    s:ask(nora, "take " .. goal.id, "refused closed")
    assert(not listed(), goal.id)
    s:ask(nora, "take " .. goal.id, "refused gone")
    world.open[lock] = nil
end

-- Among equals whoever got a parcel last moves behind the others.
local errands = sim.service.errands
errands.served = {kcpd = 5, tiefgang = 3}
list = offers(nora)
for _, offer in ipairs(list) do assert(offer.goal.id ~= "kcpd" and offer.goal.id ~= "tiefgang") end

-- Somebody without a job hears once of the work, outside of the terminal and not with a job.
local lina, news = f:join(3, "Lina")
s:put(lina, 84, 13060)
s:pass()
assert(not news.alert or not news.alert.title:find("Bulkhead"))
s:put(lina, 84, 13050)
s:pass()
assert(news.alert.title:find("Bulkhead"))
news.alert = nil
s:pass()
assert(not news.alert)

-- Whoever has a job does not hear of it.
local olaf, quiet = f:join(4, "Olaf")
shift(olaf, 6, world.jobs)
quiet.alert = nil
s:put(olaf, 84, 13050)
s:pass()
assert(not quiet.alert or not quiet.alert.title:find("Bulkhead"))

-- The administration cannot hand out a parcel, because it would be void.
assert(require("games.linden.economy.cart").grant(Record.copy(nora.economy), "parcel") == "invalid")
