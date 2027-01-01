local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
-- Fill and read the containers of a figure by article.
local Kit = {}

-- "goods" maps articles to units. Every unit that does not stack takes its own fields.
function Kit.fill(id, goods)
    local bag = Bags.new(id)
    for _, good in ipairs(Goods) do
        local count = goods[good.id] or 0
        for _ = 1, good.stack and math.min(count, 1) or count do
            local thing = good.rank and Bags.new(good.id) or Bags.article(good.id, good.stack and count or 1)
            assert(not Bags.stow(bag, thing), good.id)
        end
    end
    return bag
end

function Kit.wear(e, place, thing)
    e.worn.slots[Luggage.places[place]] = thing
    return thing
end

function Kit.worn(e, place)
    return e.worn.slots[Luggage.places[place]]
end

function Kit.pack(e, goods)
    return Kit.wear(e, "back", Kit.fill("pack", goods or {}))
end

-- The units of every article in a container without those in the bags inside.
function Kit.tally(bag)
    local counts = {}
    for _, thing in pairs(bag.slots) do counts[thing.id] = (counts[thing.id] or 0) + (thing.count or 1) end
    return counts
end

function Kit.count(bag, id)
    return Kit.tally(bag)[id] or 0
end

-- The name of a container and the first slot with this article, as a request writes them.
function Kit.at(bag, id)
    for slot = 1, Luggage[bag.id].columns * Luggage[bag.id].rows do
        if bag.slots[slot] and bag.slots[slot].id == id then return bag.key .. " " .. slot end
    end
    error("No " .. id .. " in " .. bag.id)
end

return Kit
