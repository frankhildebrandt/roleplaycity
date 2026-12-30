local Catalog = require("games.linden.closet.catalog")
local Closet = require("games.linden.closet")
local Kinds = require("games.linden.closet.kinds")
local Prices = require("games.linden.closet.catalog.prices")

-- Complete outfits at a discount. A set is only a way to pay. In the closet every part is a piece of its own.
local Sets = {shops = {}, byId = {}}

local function find(maker, key, cut)
    local found
    for _, article in pairs(Catalog.articles) do
        if article.maker == maker and article.kind.key == key and article.cut == cut then
            assert(not found, article.id)
            found = article
        end
    end
    return found
end

for _, row in ipairs(require("games.linden.closet.catalog.sets")) do
    local maker, name = unpack(row)
    local set = {id = "set-" .. name:lower():gsub(" ", "-"), maker = maker, name = name, articles = {}}
    for _, kind in ipairs(Kinds) do
        if row[kind.key] then
            local article = assert(find(maker, kind.key, row[kind.key]), name .. " " .. kind.key)
            assert(not article.season and article.shop == (set.shop or article.shop), name)
            set.shop = article.shop
            set.articles[#set.articles + 1] = article
        end
    end
    assert(not Sets.byId[set.id], set.id)
    Sets.byId[set.id], Sets.shops[set.shop] = set, Sets.shops[set.shop] or {}
    table.insert(Sets.shops[set.shop], set)
end

-- Charge only what the customer does not own yet, always at the price of the set.
function Sets.quote(set, closet)
    local missing, total = {}, 0
    for _, article in ipairs(set.articles) do
        if not Closet.owns(closet, article.content) then
            missing[#missing + 1], total = article, total + article.price
        end
    end
    return missing, #missing > 0 and Prices.set(total) or 0
end

function Sets.sold(shop, id)
    local set = Sets.byId[id]
    if set and set.shop == shop then return set end
end

-- Replace single orders by a set as soon as they complete one.
function Sets.bundle(shop, orders, closet)
    local open, bundled = {}, {}
    for _, order in ipairs(orders) do open[order.id] = order end
    for _, set in ipairs(Sets.shops[shop] or {}) do
        local missing, price = Sets.quote(set, closet)
        local complete = #missing > 1
        for _, article in ipairs(missing) do complete = complete and open[article.id] ~= nil end
        if complete then
            for _, article in ipairs(missing) do open[article.id] = nil end
            bundled[#bundled + 1] = {id = set.id, maker = set.maker, name = "Set · " .. set.name, price = price}
        end
    end
    for _, order in ipairs(orders) do
        if open[order.id] then bundled[#bundled + 1] = order end
    end
    return bundled
end

return Sets
