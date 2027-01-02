-- Everything robbed leaves one person and reaches the other in the same moment.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local ben, ida, firearms = s.ben, s.ida, s.police.firearms
local cash = s.raids.ledger.cash
local entries = {}
s.sim.service.witness = function(entry) entries[#entries + 1] = entry end

local function set(player, cents) s:change(player, function(e) e.cash = cents end) end
local function money() return ben.economy.cash + ida.economy.cash end
local function take(what) return s:step(ben, "take " .. ida.id .. " " .. what, 3) end

set(ben, 1000)
set(ida, cash + 30000)
s:change(ida, function(e)
    assert(not Bags.stow(Kit.pack(e, {apple = 3, pistol = 1}), Kit.fill("briefcase", {pistol = 1, spark = 4})))
    Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
    Kit.wear(e, "left", Bags.article("bat"))
    e.locker = Kit.fill("locker", {crowbar = 1})
    e.bank = 77000
end)
firearms:follow(ida)
local serials, before = {}, money()
for _, entry in ipairs(firearms:of(ida.number)) do serials[entry.serial] = true end

-- Searching takes time and comes first. The victim hears of it, the robber sees what is there.
s:surrender(ida)
assert(s:raid(ben, "take " .. ida.id .. " cash") == "search")
assert(not s:step(ben, "search " .. ida.id, 5) and s:heard(ida, "told") == "search")
local list = s:heard(ben, "bags")
assert(list:match("^%d+\t%d+\t%d+") == ("%d\t%d\t%d"):format(ida.id, cash + 30000, cash))
assert(list:find("pack\t1\t\tback\t0") and list:find("bat\t1\t\thand\t0") and not list:find("crowbar"))
assert(money() == before and Scene.total("pistol", ida) == 3)

-- Cash moves up to the limit of one robbery and not a cent further.
assert(not s:raid(ben, "take " .. ida.id .. " cash") and s:heard(ida, "told") == "take")
s:run(1)
assert(money() == before and ben.economy.cash == 1000)
s:run(2.3)
assert(ben.economy.cash == 1000 + cash and ida.economy.cash == 30000 and ida.economy.bank == 77000)
assert(s:heard(ida, "lost") == "Bargeld 500,00 EUR" and s:heard(ben, "got") == "Bargeld 500,00 EUR", s:heard(ida, "lost"))
assert(s:step(ben, "take " .. ida.id .. " cash", 3) == "cap" and money() == before)

-- The team can look up who took how much from whom, when and where.
local entry = entries[1]
assert(#entries == 1 and entry.kind == "robbery" and entry.cash == cash and #entry.items == 0)
assert(entry.culprit.number == ben.number and entry.victim.number == ida.number and entry.victim.account == ida.name)
assert(entry.place.x == ida.x and entry.place.z == ida.z and entry.place.floor == 0 and math.abs(entry.at - clock.unix()) < 60)

-- A whole bag, one sort and what is in the hands.
local pack = Kit.worn(ida.economy, "back")
local code = Codec.encode(pack)
assert(not take(pack.key) and Codec.encode(Kit.worn(ben.economy, "back")) == code and not Kit.worn(ida.economy, "back"))
assert(s:heard(ida, "lost"):find("Rucksack mit", 1, true))
-- One bag is one entry with everything inside and the number of each weapon.
local item, seen, numbers = entries[2].items[1], {}, 0
local function look(thing)
    seen[thing.good] = (seen[thing.good] or 0) + thing.count
    if thing.serial then
        assert(thing.good == "pistol" and serials[thing.serial])
        numbers = numbers + 1
    end
    for _, inner in ipairs(thing.content or {}) do look(inner) end
end
look(item)
assert(#entries == 2 and #entries[2].items == 1 and entries[2].cash == 0 and item.good == "pack")
assert(seen.apple == 3 and seen.briefcase == 1 and seen.spark == 4 and seen.pistol == 2 and numbers == 2)
assert(not take("pocket haze") and Scene.total("haze", ben) == 5 and Scene.total("haze", ida) == 0)
assert(not take("worn bat") and Scene.total("bat", ben) == 1 and Scene.total("bat", ida) == 0)
assert(take("pocket haze") == "gone" and take("locker crowbar") == "gone" and take("worn") == "gone")

assert(#entries == 4 and entries[3].items[1].good == "haze" and entries[3].items[1].count == 5 and not entries[3].items[1].serial)

-- Every pistol keeps its number, and the register names the robber.
firearms:follow(ida)
firearms:follow(ben)
assert(#firearms:of(ben.number) == 2 and #firearms:of(ida.number) == 1 and #firearms.list == 3)
for _, entry in ipairs(firearms.list) do assert(serials[entry.serial] and entry.state == 1) end

-- A failed write and full bags leave everything where it is.
s.f.store.failed = true
assert(take("pocket spark") == "error" and Scene.total("spark", ida) == 3)
s.f.store.failed = nil
s:change(ben, function(e)
    e.pocket, e.worn = Kit.fill("pocket", {spirit = 16}), Bags.new("worn")
    Kit.wear(e, "left", Bags.article("bat"))
    Kit.wear(e, "right", Bags.article("bat"))
end)
assert(take("pocket spark") == "full" and Scene.total("spark", ida) == 3 and #entries == 4)

-- Somebody unconscious can be robbed as well. Nothing in a robbery hurts them or keeps them down.
s:stock(ben, {ziptie = 1})
s:faint(ida)
local wounds, rest = ida.wounds, ida.economy.rest
assert(not s:step(ben, "search " .. ida.id, 5) and ben.state.tend == nil)
assert(not s:raid(ben, "take " .. ida.id .. " pocket spark"))
s:run(0.5)
assert(ben.state.tend == 1)
s:run(2.8)
assert(Scene.total("spark", ben) == 3 and not ben.state.tend and ida.wounds == wounds and ida.economy.rest <= rest)
assert(not s:step(ben, "tie " .. ida.id .. " 1", 4) and ida.state.tie == 1 and ida.state.ragdoll)
s:close()
