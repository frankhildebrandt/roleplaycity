-- Moves things and cash straight between two people. Both records are written together, so everything exists exactly once
-- at any time. Trades, gifts and robberies use the same steps.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Economy = require("games.linden.economy.service")
local Firearms = require("games.linden.police.firearms")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Seizure = require("games.linden.police.seizure")
local Transfer = {}

-- The container, the thing in this slot and whether everybody sees it there, in a hand or in the open holster. Locker and
-- ground are not on the person.
function Transfer.find(e, key, slot)
    local bag, root = Carried.container(e, key)
    if root ~= "pocket" and root ~= "worn" then return end
    return bag, bag.slots[slot], Carried.shown(e, bag)
end

local function codes(serials, thing)
    local list = {serials[thing]}
    if thing.slots then Bags.each(thing, function(inner) list[#list + 1] = serials[inner] end) end
    return table.concat(list, " ")
end

-- Take units of a stack or a whole thing out of a draft. Returns a package in the form of an exhibit, or nothing if it is
-- not there. Zero units mean all of them.
function Transfer.take(draft, serials, key, slot, count)
    local bag, thing = Transfer.find(draft, key, slot)
    if not thing or count > (thing.count or 1) then return end
    if thing.slots then
        bag.slots[slot] = nil
        return {kind = "bag", good = thing.id, content = Codec.encode(thing), amount = 1, serial = codes(serials, thing)}
    end
    local units = count == 0 and thing.count or count
    thing.count = thing.count - units
    if thing.count == 0 then bag.slots[slot] = nil end
    return {kind = "item", good = thing.id, amount = units, serial = Firearms.is(thing.id) and codes(serials, thing) or ""}
end

-- Cash out of the wallet, or nothing if there is not enough.
function Transfer.pay(draft, cents)
    local package = {kind = "cash", amount = 0, serial = ""}
    return Money.move(draft, "cash", package, "amount", cents) == "paid" and package or nil
end

-- Cash only changes hands here, so unlike an exhibit it needs no source. The package itself stays as it is.
local function receive(draft, package)
    if package.kind ~= "cash" then return Seizure.restore(draft, package) end
    return Money.move({amount = package.amount}, "amount", draft, "cash", package.amount) == "paid"
end

-- What somebody would have with all packages, or nothing if there is no room for them. Every thing looks for a fitting place
-- itself. What was out of order before, such as an article of the project leadership that has grown, is no reason to refuse.
local function credit(draft, packages)
    for _, package in ipairs(packages) do
        if not receive(draft, package) then return end
    end
    return draft
end

-- Each side is {player, draft, packages}, with the packages already taken out of the draft. Without them a side only
-- receives. Returns the two records after the exchange, or nothing, "full" and the person without enough room.
function Transfer.try(one, other)
    local first = credit(Record.copy(one.draft), other.packages)
    if not first then return nil, "full", one.player end
    local second = credit(Record.copy(other.draft), one.packages)
    if not second then return nil, "full", other.player end
    return first, second
end

-- Somebody who only receives.
function Transfer.open(player)
    return {player = player, draft = Record.copy(player.economy), packages = {}}
end

-- Book both sides at once. Firearms keep their number and change their owner. Returns the reason and the person it is
-- about if nothing has happened.
function Transfer.book(exchange, one, other)
    local first, second, whose = Transfer.try(one, other)
    if not first then return second, whose end
    if not Economy.commit(exchange.sim, one.player, first, other.player, second) then return "error" end
    for _, package in ipairs(one.packages) do exchange.police.firearms:pass(package, other.player) end
    for _, package in ipairs(other.packages) do exchange.police.firearms:pass(package, one.player) end
    Economy.show(exchange, one.player)
    Economy.show(exchange, other.player)
end

-- Book a package into the bags of somebody who must not notice. Their client asks with the last revision it knows, and the
-- booking counts up, so it starts one below. The register keeps the former owner of a weapon, because nobody took it over.
function Transfer.slip(exchange, from, draft, to, package)
    local credit = Record.copy(to.economy)
    if not Carried.store(credit, Bags.article(package.good, package.amount), true) then return "full" end
    credit.revision = credit.revision - 1
    if not Economy.commit(exchange.sim, from, draft, to, credit) then return "error" end
    exchange.police.firearms:slip(package, to)
    Economy.show(exchange, from)
end

return Transfer
