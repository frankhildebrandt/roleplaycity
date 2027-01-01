local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
-- The quick bar names articles, not places, so a key keeps working wherever the article is stowed.
local Slots = {keys = 8}

function Slots.valid(quick)
    local seen = {}
    for slot, id in pairs(quick) do
        if slot < 1 or slot > Slots.keys or not Goods[id] or Goods[id].rank or seen[id] then return false end
        seen[id] = true
    end
    return true
end

function Slots.bind(e, index, id)
    if id == "-" then
        if not e.quick[index] then return "missing" end
        e.quick[index] = nil
    else
        if not Goods[id] or not Carried.find(e, id) then return "missing" end
        if Goods[id].rank or e.quick[index] == id then return "invalid" end
        for key, current in pairs(e.quick) do
            if current == id then e.quick[key] = nil break end
        end
        e.quick[index] = id
    end
    return "bound"
end

function Slots.swap(e, a, b)
    if a == b then return "invalid" end
    if not e.quick[a] then return "missing" end
    e.quick[a], e.quick[b] = e.quick[b], e.quick[a]
    return "bound"
end

return Slots
