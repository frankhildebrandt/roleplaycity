-- Articles of the project leadership change hands like all others: traded, slipped and robbed, loose and inside a bag. No
-- piece disappears or exists twice, also without room and while nobody knows their size.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Fields = require("games.linden.creations.fields")
local Kit = require("tests.luggage")
local Scene = require("tests.robbery.scene")
Fields.forget()
local id = "neuaaa"

local function define(parts)
    local item = {index = 2048, name = "Siegelring", text = "", grams = 20, w = 1, h = 1, stack = true, sign = "gem", color = "yellow"}
    for key, value in pairs(parts or {}) do item[key] = value end
    Fields.apply(item)
end

define()
local s = Scene.new()
local sim, ben, ida, entries = s.sim, s.ben, s.ida, {}
sim.service.witness = function(entry) entries[#entries + 1] = entry end

local function ask(player, message)
    s:run(0.6)
    s.f.sent = {}
    sim.service:receive(player, message)
end

-- The hands of both are back from whatever they did before.
local function rest()
    ida.state.emote, ida.state.wave = nil, 0
    s:run(3)
end

-- Lay one thing on the table, let both confirm and return how it ended.
local function trade(player, place, count)
    rest()
    ben.nextTrade = nil
    ask(ben, "trade ask " .. ida.id)
    ask(ida, "trade accept")
    ask(player, ("trade put %s %d"):format(place, count))
    local title = s:heard(player, "table", "trade"):match("mine\t%w+\t%d+\t([^\t]*)")
    s:run(1)
    ask(ben, "trade confirm " .. ben.trade.stamp)
    ask(ida, "trade confirm " .. ida.trade.stamp)
    local result = s:heard(ben, "end", "trade") or s:heard(ben, "failed", "trade")
    ask(ben, "trade close")
    return result, title
end

local function slip(count)
    rest()
    ben.nextSlip, ben.state.activity = nil, nil
    ask(ben, ("slip %d %s %d %s"):format(ida.id, Kit.at(ben.economy.pocket, id), count, id))
    return s:heard(ben, "done", "slip") or s:heard(ben, "refused", "slip")
end

local function search()
    s:surrender(ida)
    s:run(1)
    assert(not s:step(ben, "search " .. ida.id, 5))
end

local function rob(what) return s:step(ben, "take " .. ida.id .. " " .. what, 3) end

-- What each of them has of it. Together it never changes.
local all = 12
local function has(mine, hers)
    assert(Carried.count(ben.economy, id) == mine and Carried.count(ida.economy, id) == hers and mine + hers == all,
        ("%d and %d"):format(Carried.count(ben.economy, id), Carried.count(ida.economy, id)))
end

local function named(kind, count)
    local entry = entries[#entries]
    local item = entry.items[1]
    assert(entry.kind == kind and item.good == id and item.name == "Siegelring" and item.count == count, item.name)
end

s:stock(ben, {ziptie = 1})
s:stock(ida, {})
s:change(ben, function(e)
    assert(not Bags.stow(e.pocket, Bags.article(id, 8)))
    assert(not Bags.stow(Kit.pack(e, {}), Bags.article(id, 4)))
end)

-- A part of a stack, and a bag with pieces inside.
local result, title = trade(ben, Kit.at(ben.economy.pocket, id), 3)
assert(result == "done" and title == "3 × Siegelring", title)
has(9, 3)
result, title = trade(ben, "worn 1", 0)
assert(result == "done" and title:find("Rucksack mit 4 × Siegelring", 1, true), title)
has(5, 7)
assert(slip(2) == "2 × Siegelring")
has(3, 9)
named("slip", 2)

-- A robbery takes the loose pieces and the bag.
search()
local pack = Kit.worn(ida.economy, "back")
assert(not rob("pocket " .. id) and s:heard(ida, "lost") == "5 × Siegelring")
has(8, 4)
named("robbery", 5)
assert(not rob(pack.key))
has(12, 0)
local bag = entries[#entries].items[1]
assert(bag.good == "pack" and bag.name == "Rucksack" and bag.content[1].name == "Siegelring" and bag.content[1].count == 4)

-- Without room every way leaves all pieces where they are.
local function fill(player)
    s:change(player, function(e)
        e.pocket, e.worn = Kit.fill("pocket", {spirit = 16}), Bags.new("worn")
        for _, hand in ipairs({"left", "right"}) do Kit.wear(e, hand, Bags.article("bat")) end
    end)
end
fill(ida)
assert(trade(ben, Kit.at(ben.economy.pocket, id), 0) == "full " .. ida.id)
has(12, 0)
assert(slip(0) == "full")
has(12, 0)
s:stock(ida, {})
assert(trade(ben, "worn 1", 0) == "done")
has(8, 4)
pack = Kit.worn(ida.economy, "back")
local kept = Scene.content(ida)
s:change(ben, function(e)
    local own = e.pocket.slots
    e.pocket = Kit.fill("pocket", {spirit = 15})
    for _, thing in pairs(own) do if thing.id == id then assert(not Bags.stow(e.pocket, thing)) end end
    for _, hand in ipairs({"left", "right"}) do Kit.wear(e, hand, Bags.article("bat")) end
    Kit.wear(e, "back", Bags.new("pack"))
end)
local count = #entries
search()
assert(rob(pack.key) == "full" and Scene.content(ida) == kept and #entries == count)
has(8, 4)

-- Nobody knows the article any more. The pieces still move, under the name that is left.
Fields.forget()
s:stock(ida, {})
s:change(ben, function(e)
    e.pocket, e.worn = Kit.fill("pocket", {ziptie = 1}), Bags.new("worn")
    e.pocket.slots[9], e.pocket.slots[12] = Bags.article(id, 8), Bags.article(id, 4)
end)
has(12, 0)
result, title = trade(ben, "pocket 9", 2)
assert(result == "done" and title == "2 × Unbekannter Gegenstand", title)
has(10, 2)
assert(slip(1) == "Unbekannter Gegenstand")
has(9, 3)
search()
assert(not rob("pocket " .. id))
has(12, 0)

-- Its size comes back, and the pieces lie in each other's way now. That stops nobody from giving or getting one.
define({w = 2, h = 2})
s:change(ida, function(e)
    for slot = 1, 4 do e.pocket.slots[slot] = Bags.article("apple") end
    e.pocket.slots[5], e.pocket.slots[6] = Bags.article(id, 4), Bags.article("apple")
end)
s:change(ben, function(e)
    e.pocket, e.worn = Kit.fill("pocket", {ziptie = 1}), Bags.new("worn")
    local crowded = Kit.pack(e, {})
    crowded.slots[1], crowded.slots[2] = Bags.article(id, 2), Bags.article("apple")
    e.pocket.slots[2], e.pocket.slots[3] = Bags.article(id, 2), Bags.article(id, 4)
end)
assert(Carried.fault(ben.economy) == "full" and Carried.fault(ida.economy) == "full")
has(8, 4)
assert(trade(ben, "pocket 3", 1) == "done")
has(7, 5)
assert(slip(1) == "Siegelring")
has(6, 6)
assert(trade(ben, "worn 1", 0) == "done")
has(4, 8)
pack = Kit.worn(ida.economy, "back")
search()
assert(not rob("pocket " .. id) and not rob(pack.key))
has(12, 0)
assert(Carried.count(ben.economy, "apple") == 1 and Carried.count(ida.economy, "apple") == 5)

-- The disk says the same.
local function again(player, number)
    sim:leave(player.id)
    return (s.f:join(number, player.name))
end
ben, ida = again(ben, 8), again(ida, 9)
has(12, 0)
s:close()
Fields.forget()
