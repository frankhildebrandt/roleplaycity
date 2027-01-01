-- The evidence room: everything that was seized or picked up, newest first.
local Field = require("games.linden.devices.field")
local Kinds = require("games.linden.records.kinds")
local Parts = require("games.linden.devices.files.parts")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Exhibits = {patient = true}

function Exhibits.place() return "exhibits" end

function Exhibits.request(page)
    return "exhibits " .. (Text.trim(page.search and page.search.value or "") or "")
end

local function row(ui)
    return function(entry, x, y, w)
        Widgets.row(ui, "@open " .. entry.id, x, y, w, 58)
        ui:text("Nr. " .. entry.id, x + 10, y + 19, 15, ui.theme.accent, 70, nil, "bold")
        ui:text(entry.title, x + 82, y + 19, 17, ui.theme.ink, w - 180, nil, "bold")
        ui:text(entry.serial, x + w - 10, y + 19, 14, ui.theme.soft, 90, "right")
        ui:text(entry.label ~= "" and entry.label or table.concat({entry.origin, entry.officer, Widgets.age(entry.at)}, "  ·  "),
            x + 82, y + 40, 14, ui.theme.soft, w - 94)
    end
end

function Exhibits.draw(ui, a, c)
    local page = c.page
    page.search = page.search or Field.new(Kinds.title)
    local top = Parts.field(ui, c, "search", page.search, a.x, a.y, a.w, 1, "Gegenstand, Nummer, Person oder Beschriftung suchen") + 8
    local list = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then
        return Parts.empty(ui, list, "Nichts verwahrt", "Sichergestellte Sachen und Spuren erscheinen hier.")
    end
    Widgets.list(ui, c.hud, c.data.rows, top, a.y + a.h - 6, 58, row(ui), a.x, a.w)
    Parts.more(ui, a, c.data)
end

function Exhibits.press(verb, value, c)
    if verb == "search" then c.page.focus = c.page.search
    elseif verb == "open" then c:go({name = "exhibit", id = tonumber(value)}) end
end

return Exhibits
