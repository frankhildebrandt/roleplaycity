-- The page of the menu with everything a search has found, for the police and for robbers.
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local places = {pocket = "Hosentaschen", back = "Am Rücken", hip = "An der Hüfte", hand = "In der Hand"}

-- A whole bag goes with everything that follows one step deeper. Loose things go by the sort.
local function found(rows, i, request, app)
    local row, inner = rows[i], rows[i + 1]
    local whole = Goods[row.good].rank
    local full = whole and inner and inner.depth > row.depth
    local text = ("    "):rep(row.depth) .. (row.count > 1 and row.count .. " × " or "") .. Goods[row.good].name
    return {text = text .. (full and " samt Inhalt" or ""),
            note = row.serials ~= "" and row.serials or places[row.place] or "", app = app,
            send = ("%s %s%s"):format(request, row.bag, whole and "" or " " .. row.good)}
end

-- "left" limits the cents that may still be taken.
local function cash(bags, request, app)
    local limited = bags.left and bags.left < bags.cash
    return {text = limited and "Bargeld  ·  " .. Money.format(bags.cash) or "Bargeld",
            note = limited and "noch " .. Money.format(bags.left) or Money.format(bags.cash),
            send = request .. " cash", app = app}
end

-- "hint" says what the key does with a row, "request" starts the message it sends. Without "bags" nothing is known yet.
return function(bags, hint, request, app)
    local list = {{text = bags and "Durchsuchung  ·  " .. hint or "Durchsuchung", caption = true}}
    if bags then
        if bags.cash > 0 then list[2] = cash(bags, request, app) end
        for i = 1, #bags.rows do list[#list + 1] = found(bags.rows, i, request, app) end
        if #list == 1 then list[2] = {text = "Nichts dabei", caption = true} end
    end
    list[#list + 1] = {text = "Zurück", page = "main"}
    return list
end
