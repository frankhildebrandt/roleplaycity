-- The money in a saved record: that of a figure as "cash" and "bank", that of an organisation as "till". It also tells
-- whether the figure is dead.
local Succession = require("games.linden.character.succession")
local Worth = {}

-- Nothing for a record without money, like one from before there was any.
function Worth.read(name, data)
    if name:sub(1, 1) == "$" then
        local till = data:match("^account%d+ %d+ (%d+)%f[%s]")
        return till and {cash = 0, bank = 0, till = tonumber(till)}
    end
    local head = data:sub(1, 80):gsub("^linden8 %d ", ""):gsub("^linden[67] [012] ", "linden5 ")
    local cash, bank = head:match("^linden5 %d+:(%d+):(%d+):")
    return cash and {cash = tonumber(cash), bank = tonumber(bank), till = 0, dead = Succession.label(data) ~= nil}
end

function Worth.total(worth)
    return worth and worth.cash + worth.bank + worth.till or 0
end

return Worth
