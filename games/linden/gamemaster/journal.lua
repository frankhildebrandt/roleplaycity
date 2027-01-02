-- Every use of the tools with name and time. Somebody who plays a guest role is listed with the own figure.
local Wire = require("games.linden.records.wire")
local Journal = require("games.linden.records.chronicle").extend({
    table = "gamemaster_log", most = 10000, size = 60, numbers = {}, columns = {"name", "account", "deed"},
})

function Journal:note(player, deed)
    local own = player.guest or player
    self:add({name = own.characterName or own.name, account = player.account, deed = deed})
end

-- The latest entries for the menu, without the accounts.
function Journal:rows()
    local rows = {}
    for i, item in ipairs((self:page(math.huge))) do
        rows[i] = Wire.row(("%.0f"):format(item.at), item.name, item.deed)
    end
    return rows
end

return Journal
