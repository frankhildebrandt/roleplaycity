-- Moves things from one person straight to another. Both records are written together, so everything exists exactly once at
-- any time. Gifts and robberies use the same steps.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Economy = require("games.linden.economy.service")
local Firearms = require("games.linden.police.firearms")
local Record = require("games.linden.economy.record")
local Seizure = require("games.linden.police.seizure")
local Transfer = {}

-- The container, the thing in this slot and whether everybody sees it there. Locker and ground are not on the person.
function Transfer.find(e, key, slot)
    local bag, root = Carried.container(e, key)
    if root ~= "pocket" and root ~= "worn" then return end
    return bag, bag.slots[slot], bag == e.worn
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

-- What somebody would have with all packages, or nothing if there is no room for them.
function Transfer.credit(e, packages)
    local credit = Record.copy(e)
    for _, package in ipairs(packages) do
        if not Seizure.restore(credit, package) then return end
    end
    return not Carried.fault(credit) and credit or nil
end

-- Book the draft of the giver and the packages taken out of it. Firearms keep their number and change their owner. Returns
-- the reason if nothing has happened.
function Transfer.book(exchange, from, draft, to, packages)
    local credit = Transfer.credit(to.economy, packages)
    if not credit then return "full" end
    if not Economy.commit(exchange.sim, from, draft, to, credit) then return "error" end
    for _, package in ipairs(packages) do exchange.police.firearms:pass(package, to) end
    Economy.show(exchange, from)
    Economy.show(exchange, to)
end

return Transfer
