local Text = require("games.linden.social.text")
local Bags = require("games.linden.economy.bags")
local Rules = {
    roles = {buy = "Einkauf", sell = "Lieferdienst"},
    goods = {"water", "apple", "bread", "pastry", "coffee", "stew", "beer", "spirit"},
    capacity = 99, team = 8, orders = 8, timeout = 10 * 60 * 60,
}

for _, id in ipairs(Rules.goods) do Rules.goods[id] = true end

function Rules.integer(n, maximum)
    return type(n) == "number" and n % 1 == 0 and n >= 1 and n <= maximum
end

function Rules.title(value)
    return type(value) == "string" and Text.valid(value) and Text.trim(value) == value
       and Text.length(value) >= 2 and Text.length(value) <= 28 and not value:find("  ")
end

-- Match the printable Latin-1 alphabet used by the game rather than the host locale.
function Rules.key(name)
    return (name:lower():gsub("\195([\128-\150\152-\158])", function(low)
        return "\195" .. string.char(low:byte() + 32)
    end))
end

function Rules.quantity(text)
    local n = tonumber(text)
    if Rules.integer(n, Bags.stack) and tostring(n) == text then return n end
end

function Rules.carried(e, id)
    return (e.pocket[id] or 0) + (e.pack and e.pack[id] or 0)
end

-- Only mutate a disposable profile draft. A partial stack must never reach the live bags.
function Rules.transfer(e, firm, id, count, intoStock)
    local stock = firm.stock[id] or 0
    if intoStock then
        if stock + count > Rules.capacity then return "capacity" end
        if Rules.carried(e, id) < count then return "missing" end
        for _ = 1, count do Bags.take(e.pocket[id] and e.pocket or e.pack, id) end
        firm.stock[id] = stock + count
    else
        if stock < count then return "stock" end
        for _ = 1, count do
            if not Bags.stow(e, id) then return "full" end
        end
        firm.stock[id] = stock > count and stock - count or nil
    end
end

return Rules
