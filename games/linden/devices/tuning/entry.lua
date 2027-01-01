-- One entry in full: who, when, on whose car and every single value before and after.
local Logbook = require("games.linden.garage.logbook")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.tuning.rows")
local Widgets = require("games.linden.devices.widgets")
local Entry = {}

function Entry.draw(ui, a, c)
    local entry = c.page.entry
    entry.changes = entry.changes or Rows.changes(entry)
    ui:text(("%s  ·  %s %s"):format(Rows.actions[entry.action], Logbook.plate(entry), Rows.model(entry)), a.x, a.y + 14, 22,
        ui.theme.ink, a.w, nil, "bold")
    local lines = {
        ("%s  ·  %s  ·  Konto %s"):format(entry.name, Rows.role(entry), entry.account),
        Rows.date(entry.at) .. (entry.driver ~= "" and "  ·  Am Steuer: " .. entry.driver or ""),
    }
    for i, line in ipairs(lines) do ui:text(line, a.x, a.y + 18 + 24 * i, 16, ui.theme.soft, a.w) end
    local top = a.y + 92
    Widgets.list(ui, c.hud, entry.changes, top, a.y + a.h, 36, function(change, x, y, w)
        Widgets.row(ui, nil, x, y, w, 36)
        ui:text(change[1], x + 10, y + 18, 16, ui.theme.soft, w * 0.28)
        ui:text(change[2], x + w * 0.32, y + 18, 16, ui.theme.ink, w * 0.3)
        ui:text(">", x + w * 0.64, y + 18, 16, ui.theme.soft)
        ui:text(change[3], x + w * 0.68, y + 18, 16, ui.theme.ink, w * 0.31, nil, "bold")
    end, a.x, a.w)
end

return Entry
