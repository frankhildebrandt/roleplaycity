-- Things that changed hands, in words. A package is {kind, good, amount, content, serial} like an exhibit of the police.
local Codec = require("games.linden.economy.codec")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Space = require("games.linden.economy.space")

local function name(id) return Goods[id] and Goods[id].name or "Gegenstand" end

-- Everything in a bag down to the innermost one.
local function inside(rows, bag, depth)
    for slot = 1, Space.count(bag) do
        local thing = bag.slots[slot]
        if thing then
            rows[#rows + 1] = {name = name(thing.id), count = thing.count or 1, depth = depth}
            if thing.slots then inside(rows, thing, depth + 1) end
        end
    end
end

return function(packages)
    local rows = {}
    for _, package in ipairs(packages or {}) do
        if package.kind == "cash" then
            rows[#rows + 1] = {name = "Bargeld " .. Money.format(package.amount), count = 1}
        else
            rows[#rows + 1] = {name = name(package.good), count = package.amount or 1, serial = package.serial}
            local bag = package.kind == "bag" and Codec.decode(package.content)
            if bag then inside(rows, bag, 1) end
        end
    end
    return rows
end
