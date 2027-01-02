-- Two people lay things on a table. Only what both have confirmed changes hands, and then all of it at once.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = require("tests.trade.scene")
local Service = require("games.linden.trade.service")
local s = Scene.new()
local ben, ida, doctor, firearms = s.ben, s.ida, s.doctor, s.police.firearms

local function pockets(player) return player.economy.pocket end
local function money() return ben.economy.cash + ida.economy.cash end

s:stock(ben, {haze = 5, apple = 2, pistol = 1})
s:stock(ida, {spark = 4, pistol = 1})
firearms:follow(ben)
firearms:follow(ida)
local mine, hers = firearms:of(ben.number)[1].serial, firearms:of(ida.number)[1].serial
local cents, wallet = money(), ben.economy.cash
local before, other = Scene.content(ben), Scene.content(ida)

-- Both see both sides live, and nobody else hears of it.
s:open()
assert(not s:put(ben, pockets(ben), "haze", 2))
local here, there = s:table(ben), s:table(ida)
assert(here.stamp == there.stamp and here.rows[1]:find("^mine\thaze\t2\t2 × Hafennebel\tpocket\t%d+$"), here.rows[1])
assert(there.rows[1] == "theirs\thaze\t2\t2 × Hafennebel" and #there.rows == 1 and not s:heard(doctor, "table"))
assert(not s:put(ben, pockets(ben), "haze", 3) and #s:table(ben).rows == 1)
assert(not s:put(ben, pockets(ben), "pistol") and not s:put(ida, pockets(ida), "pistol") and not s:put(ida, pockets(ida), "spark", 1))
assert(not s:pay(ben, 1500) and not s:pay(ida, 700))
local view = s:table(ida)
assert(view.cash == 700 and view.credit == 1500 and #view.rows == 4)
assert(Scene.content(ben) == before and Scene.content(ida) == other and money() == cents)

-- A table that has just changed cannot be confirmed yet, and an old number never.
assert(s:confirm(ben) == "wait")
s:trade(ben, "confirm " .. ben.trade.stamp - 1)
assert(s:heard(ben, "refused") == "changed" and not ben.trade.sides[ben].ready)
s:run(Service.settle + 0.1)
assert(not s:confirm(ben) and s:table(ida).theirs and not s:table(ida).mine)
assert(not s:confirm(ben) and ben.trade and Scene.content(ben) == before)

-- Any change lifts both confirmations, also one that arrives at the moment of the second one.
local stamp = ben.trade.stamp
assert(not s:pay(ben, 1000) and not s:table(ida).theirs)
s:trade(ida, "confirm " .. stamp)
assert(s:heard(ida, "refused") == "changed" and not ida.trade.sides[ida].ready and money() == cents)
s:run(Service.settle + 0.1)
assert(not s:confirm(ida) and not s:put(ida, pockets(ida), "spark", 2))
assert(not ben.trade.sides[ben].ready and not ida.trade.sides[ida].ready)
s:run(Service.settle + 0.1)
s:confirm(ben)
s:trade(ben, "revoke")
assert(not s:table(ida).theirs)
s:confirm(ida)
assert(Scene.content(ben) == before and ben.trade)
s:confirm(ben)
assert(s:heard(ben, "end") == "done" and s:heard(ida, "end") == "done" and not ben.trade and not ida.trade)

-- Everything has moved exactly once, and the register knows both pistols by their old numbers.
assert(Scene.total("haze", ben) == 2 and Scene.total("haze", ida) == 3 and Scene.total("spark", ben) == 2 and Scene.total("spark", ida) == 2)
assert(ben.economy.cash == wallet - 1000 + 700 and money() == cents)
firearms:follow(ben)
firearms:follow(ida)
assert(#firearms.list == 2 and firearms.bySerial[mine].owner == ida.number and firearms.bySerial[hers].owner == ben.number)
assert(firearms.bySerial[mine].state == 1 and firearms.bySerial[hers].state == 1)
s:trade(ben, "confirm 9")
s:trade(ida, "confirm 9")
assert(#s.f.sent == 0 and Scene.total("haze", ben, ida) == 5)

-- Everybody sees the two reach out, but not what for.
assert(ben.state.pass == 1 and ida.state.pass == 2 and not ben.state.passGood)
s:run(2.2)
assert(not ben.state.pass and not ben.handover)

-- An empty side is a gift, two empty ones are nothing. A whole bag keeps its content.
s:change(ben, function(e)
    assert(not Bags.stow(Kit.pack(e, {apple = 3, pistol = 1}), Kit.fill("briefcase", {spark = 4})))
end)
firearms:follow(ben)
local code = Codec.encode(Kit.worn(ben.economy, "back"))
s:open()
s:run(Service.settle + 0.1)
assert(s:confirm(ben) == "empty")
assert(not s:put(ben, Kit.worn(ben.economy, "back"), "apple"))
assert(s:put(ben, ben.economy.worn, "pack") == "inside" and #ben.trade.sides[ben].rows == 1)
local key, slot = Kit.at(Kit.worn(ben.economy, "back"), "apple"):match("^(%S+) (%d+)$")
s:trade(ben, ("drop %s %d"):format(key, slot))
assert(#s:table(ida).rows == 0)
s:trade(ben, ("drop %s %d"):format(key, slot))
assert(s:heard(ben, "refused") == "changed")
assert(not s:put(ben, ben.economy.worn, "pack"))
assert(s:put(ben, Kit.worn(ben.economy, "back"), "apple") == "inside")
s:run(Service.settle + 0.1)
s:confirm(ida)
s:confirm(ben)
assert(s:heard(ida, "end") == "done" and ben.state.passGood == "pack")
assert(Codec.encode(Kit.worn(ida.economy, "back")) == code and not Kit.worn(ben.economy, "back") and #firearms.list == 3)
s:run(2.2)

-- A parcel for delivery keeps the name its order knows, so whoever gets it can deliver it.
local parcel = Bags.new("parcel")
s.sim.service.errands.open[parcel.key] = {goal = require("games.linden.errands.goals")[1], taker = ben.name, ends = math.huge}
s:change(ben, function(e)
    e.worn = Bags.new("worn")
    Kit.wear(e, "left", parcel)
end)
s:change(ida, function(e) e.worn = Bags.new("worn") end)
s:open()
assert(not s:put(ben, ben.economy.worn, "parcel"))
s:run(Service.settle + 0.1)
s:confirm(ida)
s:confirm(ben)
assert(s:heard(ida, "end") == "done" and ida.state.passGood == "parcel" and not Kit.worn(ben.economy, "left"))
local held = {}
require("games.linden.errands.parcels").each(ida.economy, function(name) held[#held + 1] = name end)
assert(#held == 1 and held[1] == parcel.key)
s:run(2.2)

-- Full bags do not matter as long as the same room gets free.
local bags = {left = "bat", right = "bat"}
local function load(player)
    s:change(player, function(e)
        e.pocket, e.worn = Kit.fill("pocket", {spirit = 16}), Bags.new("worn")
        for place, id in pairs(bags) do Kit.wear(e, place, Bags.article(id)) end
    end)
end
load(ben)
load(ida)
s:open()
assert(not s:put(ben, ben.economy.worn, "bat"))
s:run(Service.settle + 0.1)
s:confirm(ben)
s:confirm(ida)
assert(s:heard(ida, "failed") == "full " .. ida.id and s:heard(ben, "failed") == "full " .. ida.id and ben.trade)
assert(not ben.trade.sides[ben].ready and Scene.total("bat", ben, ida) == 4 and Scene.total("spirit", ben, ida) == 32)
assert(not s:put(ida, pockets(ida), "spirit"))
s:run(Service.settle + 0.1)
s:confirm(ben)
s:confirm(ida)
assert(s:heard(ida, "end") == "done" and Scene.total("bat", ben, ida) == 4 and Scene.total("spirit", ben) == 17)
s:close()
