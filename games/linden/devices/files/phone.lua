-- The past calls of a person. Opening them leaves an entry in the log.
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Phone = {}

function Phone.request(page) return "calls " .. page.number end
function Phone.place() return "calls" end

local function kind(call)
    if call.missed then return "Verpasst" end
    local length = call.seconds and (", %d:%02d min"):format(math.floor(call.seconds / 60), call.seconds % 60) or ", kein Gespräch"
    return (call.out and "Ausgehend" or "Eingehend") .. length
end

local function row(ui)
    return function(call, x, y, w)
        local hotline = Phonebook.hotline(call.number)
        local known = not hotline and call.name ~= call.number
        Widgets.row(ui, known and "@person " .. call.number or nil, x, y, w, 54)
        People.face(ui, call, x + 26, y + 26, 17)
        ui:text(call.name, x + 54, y + 17, 17, ui.theme.ink, w - 180, nil, "bold")
        local origin = hotline and not Phonebook.booth(call.number) and "Hotline  ·  " or known and call.number .. "  ·  " or ""
        ui:text(origin .. kind(call), x + 54, y + 37, 14, ui.theme.soft, w - 180)
        ui:text(Widgets.age(call.at), x + w - 8, y + 27, 14, ui.theme.soft, 110, "right")
    end
end

function Phone.draw(ui, a, c)
    ui:text("Anrufliste von " .. c.page.person, a.x, a.y + 14, 21, ui.theme.ink, a.w, nil, "bold")
    ui:text("Dieser Einblick steht im Protokoll.", a.x, a.y + 38, 15, ui.theme.soft, a.w)
    local list = {x = a.x, y = a.y + 54, w = a.w, h = a.h - 54}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then return Parts.empty(ui, list, "Keine Anrufe", "Mit dieser Nummer wurde noch nicht telefoniert.") end
    Widgets.list(ui, c.hud, c.data.rows, list.y, list.y + list.h - 6, 54, row(ui), a.x, a.w)
end

return Phone
