-- Who owned a private car before, from a tap in the register.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.tuning.rows")
local Widgets = require("games.linden.devices.widgets")
local Keepers = {}

function Keepers.place() return "keepers" end
function Keepers.request(page) return "keepers " .. page.plate end

function Keepers.draw(ui, a, c)
    ui:text(c.page.plate, a.x, a.y + 14, 22, ui.theme.ink, a.w, nil, "bold")
    Parts.title(ui, "Halterwechsel", a.x, a.y + 44, a.w)
    local list = {x = a.x, y = a.y + 62, w = a.w, h = a.h - 62}
    if not c.data then return Parts.loading(ui, list) end
    Widgets.list(ui, c.hud, c.data.rows, list.y, a.y + a.h - 6, 54, function(change, x, y, w)
        Widgets.row(ui, nil, x, y, w, 54)
        ui:text("Von " .. change.from .. " an " .. change.to, x + 10, y + 17, 17, ui.theme.ink, w - 20, nil, "bold")
        ui:text(Rows.date(change.at), x + 10, y + 37, 14, ui.theme.soft, w - 20)
    end, a.x, a.w)
end

return Keepers
