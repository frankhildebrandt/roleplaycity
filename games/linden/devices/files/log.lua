-- Who changed what, for the command of the department.
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Log = {}

function Log.request() return "log" end
function Log.place() return "log" end

function Log.draw(ui, a, c)
    if not c.data then return Parts.loading(ui, a) end
    if #c.data.rows == 0 then return Parts.empty(ui, a, "Noch keine Einträge", "Änderungen an den Akten stehen hier.") end
    Widgets.list(ui, c.hud, c.data.rows, a.y, a.y + a.h - 6, 46, function(entry, x, y, w)
        Widgets.row(ui, nil, x, y, w, 46)
        ui:text(entry.subject, x + 8, y + 14, 16, ui.theme.ink, w - 120, nil, "bold")
        ui:text(entry.name .. "  ·  " .. entry.action, x + 8, y + 33, 14, ui.theme.soft, w - 120)
        ui:text(Widgets.age(entry.at), x + w - 8, y + 23, 14, ui.theme.soft, 100, "right")
    end, a.x, a.w)
end

return Log
