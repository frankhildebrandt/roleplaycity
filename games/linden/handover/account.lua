-- What one robbery or one slipped thing has really moved, for the team to settle a dispute afterwards. Nothing of this may
-- reach any client, not even the one of the person it happened to.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Firearms = require("games.linden.police.firearms")
local Goods = require("games.linden.economy.goods")
local Space = require("games.linden.economy.space")
local Account = {}

-- The serial numbers of a package stand in the order in which its weapons are found.
local function describe(thing, serials)
    local item = {good = thing.id, name = Goods[thing.id].name, count = thing.count or 1,
                  serial = Firearms.is(thing.id) and serials() or nil}
    if not thing.slots then return item end
    item.content = {}
    for slot = 1, Space.count(thing) do
        if thing.slots[slot] then item.content[#item.content + 1] = describe(thing.slots[slot], serials) end
    end
    return item
end

local function person(player)
    return {number = player.number, name = player.characterName or player.name, account = player.name}
end

-- Call this once per booking and only after it is saved. "kind" is "slip" or "robbery", the culprit is who did it, and the
-- packages are those of transfer.lua. The entry goes to `exchange.witness`, which the log of the team sets:
-- {kind, at, place = {x, z, floor}, culprit = {number, name, account}, victim = the same, cash in cents,
-- items = {{good, name, count, serial, content = the same list for a bag}}}.
function Account.note(exchange, kind, culprit, victim, packages)
    if not exchange.witness then return end
    local entry = {kind = kind, at = clock.unix(), culprit = person(culprit), victim = person(victim), cash = 0, items = {},
                   place = {x = victim.x, z = victim.z, floor = victim.state.floor or 0}}
    for _, package in ipairs(packages) do
        if package.kind == "cash" then entry.cash = entry.cash + package.amount
        else
            local thing = package.kind == "bag" and Codec.decode(package.content) or Bags.article(package.good, package.amount)
            entry.items[#entry.items + 1] = describe(thing, package.serial:gmatch("%S+"))
        end
    end
    exchange.witness(entry)
end

return Account
