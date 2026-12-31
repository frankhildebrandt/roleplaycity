-- All jobs of the server.
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local List = {}

function List.draw(ui, a, c)
    local answer = Stack.fetch(c, "list")
    if not answer then return Rows.loading(ui, a) end
    ui:text(Rows.count(#answer.rows, "Ein Job", "Jobs"), a.x, a.y + 20, 16, ui.theme.soft, a.w - 170)
    ui:button("@new", "Neuer Job", a.x + a.w - 150, a.y, 150, 38)
    Widgets.list(ui, c.hud, answer.rows, a.y + 48, a.y + a.h, 58, function(row, x, y, w)
        Widgets.row(ui, "@open " .. row[1], x, y, w, 58)
        ui:text(row[5], x + 10, y + 19, 18, ui.theme.ink, w * 0.6, nil, "bold")
        ui:text(Rows.stations[tonumber(row[4])], x + 10, y + 41, 14, ui.theme.soft, w * 0.6)
        ui:text(Rows.count(tonumber(row[2]), "Eine Person", "Leute") .. "  ·  " .. Rows.count(tonumber(row[3]), "ein Rang", "Ränge"),
            x + w - 12, y + 29, 16, ui.theme.accent, w * 0.36, "right")
    end, a.x, a.w)
end

function List.press(verb, value, c)
    if verb == "new" then Stack.go(c, {name = "form"})
    elseif verb == "open" then Stack.go(c, {name = "job", job = tonumber(value)}) end
end

return List
