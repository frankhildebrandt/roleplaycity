-- Who is in custody and for how long.
local Offences = require("games.linden.records.offences")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Jail = {}

function Jail.request() return "jail" end
function Jail.place() return "jail" end

local function present(rows)
    local list = {}
    for _, ticket in ipairs(rows) do if Parts.left(ticket) then list[#list + 1] = ticket end end
    return list
end

function Jail.draw(ui, a, c)
    if not c.data then return Parts.loading(ui, a) end
    local list = present(c.data.rows)
    if #list == 0 then return Parts.empty(ui, a, "Alle Zellen frei", "Wer eine Haftzeit bekommt, erscheint hier.") end
    Widgets.list(ui, c.hud, list, a.y, a.y + a.h - 6, 60, function(ticket, x, y, w)
        Widgets.row(ui, "@person " .. ticket.person, x, y, w, 60)
        ui:text(ticket.name, x + 10, y + 19, 18, ui.theme.ink, w - 250, nil, "bold")
        ui:text(Offences.describe(ticket.offences) .. "  ·  " .. ticket.officer, x + 10, y + 41, 14, ui.theme.soft, w - 250)
        ui:text(Parts.left(ticket), x + w - 124, y + 30, 18, ui.theme.accent, 110, "right", "bold")
        if c:may("release") then Parts.confirm(ui, c, "release " .. ticket.id, "Entlassen", x + w - 110, y + 13, 102, 34) end
    end, a.x, a.w)
end

function Jail.press(verb, value, c, action)
    if verb == "release" and c:sure(action) then c:send("release " .. value) end
end

return Jail
