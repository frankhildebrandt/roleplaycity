-- The calls from public telephones with both names. "dialled" is the number somebody chose, "reached" the figure that it
-- rang at, and the seconds are negative if nobody answered.
local Chronicle = require("games.linden.records.chronicle")

return Chronicle.extend({
    table = "payphone_calls", most = 2000, size = 50, numbers = {seconds = true},
    columns = {"place", "name", "account", "number", "dialled", "reached", "seconds"},
})
