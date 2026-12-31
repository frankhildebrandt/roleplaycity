-- Every change to every car, searchable by the people involved and by the plate.
local Parts = require("games.linden.devices.files.parts")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Rows = require("games.linden.devices.tuning.rows")
local Log = {}

function Log.draw(ui, a, c, fetch)
    local y = Field.draw(ui, c.search, a.x, a.y, a.w, 1, "Name, Konto oder Kennzeichen, dann Enter", c.time) + 10
    local list = {x = a.x, y = y, w = a.w, h = a.y + a.h - y}
    local text = Text.trim(c.page.text or "")
    local log = fetch(c, ("all %d%s"):format(Rows.before(c), text ~= "" and " " .. text or ""))
    if not log then return Parts.empty(ui, list, "Einen Moment", "Das Protokoll wird geladen.") end
    if #log.rows == 0 then return Parts.empty(ui, list, "Keine Einträge", text == "" and "Noch wurde kein Wagen verändert." or "Zu dieser Suche gibt es nichts.") end
    Rows.log(ui, list, c, log, true)
end

return Log
