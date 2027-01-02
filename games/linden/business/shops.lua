local Goods = require("games.linden.economy.goods")
local Places = require("games.linden.economy.places")
-- The counters that the server team can hand over to a business. Machines need nobody, the trade in the Seilerei leaves no
-- trace, and the pawnbroker and the motel sell more than goods from a shelf.
local Shops = {list = {}}
local kept = {gaengeviertel = true, threetides = true}

local function suits(place)
    if #place.stock == 0 or place.cabinet or place.night or kept[place.id] then return false end
    for _, id in ipairs(place.stock) do if not Goods[id] then return false end end
    return true
end

for _, place in ipairs(Places) do
    if suits(place) then
        table.insert(Shops.list, place)
        Shops.list[place.id] = place
    end
end

-- The hatch of a pharmacy sells for the same shop as its counter.
function Shops.at(id)
    local place = type(Places[id]) == "table" and Places[id]
    return place and Shops.list[place.night and place.night.id or id]
end

-- The price of a piece in the store, for an order as well as for a return. It lies above what the pawnbroker pays.
function Shops.wholesale(id)
    return math.ceil(Goods[id].price * 0.6 / 5) * 5
end

-- Whether a business can order or return a good: it lies in the store, or one of the shops sells it.
function Shops.trades(account, good)
    if account.stock[good] then return true end
    for _, place in ipairs(Shops.list) do
        if account.shops[place.id] then
            for _, other in ipairs(place.stock) do if other == good then return true end end
        end
    end
    return false
end

-- Everything that the shops of a business sell or that still lies in its store.
function Shops.goods(account)
    local list, seen = {}, {}
    local function add(id)
        if not seen[id] then list[#list + 1], seen[id] = id, true end
    end
    for _, place in ipairs(Shops.list) do
        if account.shops[place.id] then for _, id in ipairs(place.stock) do add(id) end end
    end
    for id in pairs(account.stock) do add(id) end
    table.sort(list, function(a, b) return Goods[a].index < Goods[b].index end)
    return list
end

return Shops
