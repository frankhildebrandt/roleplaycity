-- Whatever closes the table early leaves everything where it was, and both learn the reason.
local Kit = require("tests.luggage")
local Scene = require("tests.trade.scene")
local Service = require("games.linden.trade.service")
local s = Scene.new()
local sim, ben, ida = s.sim, s.ben, s.ida

local function home()
    for _, player in ipairs({ben, ida}) do
        local state = player.state
        state.cuffs, state.device, state.carry, state.floor, state.ragdoll, state.depth = nil, nil, nil, 0, nil, nil
        player.economy.rest, player.nextTrade, player.tableCredits = 0, nil, nil
    end
    s:put(ida, Scene.field.x, Scene.field.z + 32)
    s:face(ben, ida)
    s:stock(ben, {haze = 5, spark = 3})
    s:stock(ida, {apple = 2})
    s:change(ben, function(e) e.cash = 20000 end)
end

local function laid()
    home()
    s:open()
    assert(not s:put(ben, ben.economy.pocket, "haze", 2) and not s:pay(ben, 500) and not s:put(ida, ida.economy.pocket, "apple"))
    s:run(Service.settle + 0.1)
    assert(not s:confirm(ben))
end

local function unchanged(reason)
    for _, player in ipairs({ben, ida}) do
        assert(s:heard(player, "end") == reason, tostring(s:heard(player, "end")) .. " instead of " .. reason)
        assert(not player.trade and not player.state.pass)
    end
    assert(not next(sim.service.trade.active) and Scene.total("haze", ida) == 0 and Scene.total("apple", ben) == 0)
end

-- The request.
home()
s:trade(ben, "ask " .. ida.id)
s:trade(ben, "accept")
assert(ben.trade and not ben.trade.sides)
s:trade(ida, "decline")
unchanged("declined")
s:trade(ben, "ask " .. ida.id)
assert(s:heard(ben, "refused") == "wait")
ben.nextTrade = nil
s:trade(ben, "ask " .. ida.id)
s:run(Service.wait + 0.2)
unchanged("timeout")
for _, entry in ipairs({{"ask 99", "offline"}, {"ask " .. ben.id, "far"}}) do
    ben.nextTrade = nil
    s:trade(ben, entry[1])
    assert(s:heard(ben, "refused") == entry[2], entry[1])
end
ida.state.cuffs, ben.nextTrade = 2, nil
s:trade(ben, "ask " .. ida.id)
assert(s:heard(ben, "refused") == "busy")

-- An open table with one confirmation.
local function collapse() require("games.linden.economy.recovery").collapse(sim.service, ida) end
for _, entry in ipairs({
    {"closed", function() s:trade(ida, "close") end}, {"far", function() s:put(ida, Scene.field.x, Scene.field.z + 40) end},
    {"busy", function() ida.state.cuffs = 2 end}, {"busy", function() ben.state.cuffs = 1 end},
    {"busy", function() ben.state.carry = 3 end}, {"busy", collapse},
}) do
    laid()
    s.f.sent = {}
    entry[2]()
    s:run(0.2)
    unchanged(entry[1])
    s:trade(ida, "confirm 4")
    assert(#s.f.sent == 0)
end

-- The second confirmation arrives in the same tick in which the cuffs close.
laid()
ben.state.cuffs = 2
s:confirm(ida)
unchanged("busy")

-- Whoever eats, moves or spends something takes it off the table, and the other one has to confirm again.
laid()
s:stock(ben, {haze = 4, spark = 3})
s:confirm(ida)
assert(ben.trade and #ben.trade.sides[ben].rows == 0 and ben.trade.sides[ben].cash == 500 and not ben.trade.sides[ida].ready)
s:change(ben, function(e) e.cash = 100 end)
s:run(0.2)
assert(ben.trade.sides[ben].cash == 0 and #ben.trade.sides[ida].rows == 1)
s:trade(ben, "close")

-- A failed write books nothing and keeps the table open. The next try works.
laid()
local cents = ben.economy.cash + ida.economy.cash
s.f.store.failed = true
s:confirm(ida)
assert(s:heard(ben, "failed") == "error 0" and ben.trade and Scene.total("haze", ben) == 5 and Scene.total("apple", ida) == 2)
s.f.store.failed = nil
s:run(Service.settle + 0.1)
s:confirm(ida)
s:confirm(ben)
assert(Scene.total("haze", ben) == 3 and Scene.total("haze", ida) == 2 and Scene.total("apple", ben) == 1)
assert(ben.economy.cash + ida.economy.cash == cents)
s:run(2.2)

-- Nonsense, more than there is, and a flood.
home()
s:open()
for message, reason in pairs({["put pocket"] = "invalid", ["put pocket 1 99"] = "changed", ["put locker 1 0"] = "changed",
    ["put pocket 32 0"] = "changed", ["cash -5"] = "invalid", ["cash 99999999"] = "funds", ["drop pocket 3"] = "changed"}) do
    s:run(0.2)
    s:trade(ben, message)
    assert(s:heard(ben, "refused") == reason, message)
end
for _ = 1, 20 do s:trade(ben, "cash 5") end
assert(s:heard(ben, "refused") == "wait")
s:trade(ben, "close")

-- A lost connection, before and after the booking.
for _, leaver in ipairs({"ben", "ida"}) do
    for _, booked in ipairs({false, true}) do
        laid()
        if booked then s:confirm(ida) end
        local gone, stays = s[leaver], leaver == "ben" and ida or ben
        s.f.sent = {}
        sim:leave(gone.id)
        assert(s:heard(stays, "end") == (not booked and "offline" or nil) and not stays.trade and not stays.state.pass)
        s.f:join(gone.id, gone.name)
        s[leaver] = sim.players[gone.id]
        ben, ida = s.ben, s.ida
        assert(Scene.total("haze", ben) == (booked and 3 or 5) and Scene.total("haze", ida) == (booked and 2 or 0), leaver)
        assert(Scene.total("apple", ben, ida) == 2 and Scene.total("apple", ben) == (booked and 1 or 0))
    end
end
s:close()
