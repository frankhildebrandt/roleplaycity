-- Every use of the tools with name and time.
local Wire = require("games.linden.records.wire")
local Text = require("games.linden.social.text")
local Journal = require("games.linden.records.chronicle").extend({
    table = "gamemaster_log", most = 10000, size = 60, numbers = {}, columns = {"name", "account", "deed"},
})

-- The latest entries for the menu, without the accounts. It has no room for the whole text of a long announcement.
function Journal:rows()
    local rows = {}
    for i, item in ipairs((self:page(math.huge))) do
        rows[i] = Wire.row(("%.0f"):format(item.at), item.name, Text.short(item.deed, 120))
    end
    return rows
end

return Journal
