-- Look somebody up by name, number or mark. Other pages use the same list to pick a person.
local People = require("games.linden.devices.people")
local Field = require("games.linden.devices.field")
local Kinds = require("games.linden.records.kinds")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Search = {patient = true}

function Search.request(page)
    return "people " .. (Text.trim(page.search and page.search.value or "") or "")
end

function Search.place() return "people" end

local function row(ui, c)
    return function(person, x, y, w)
        Widgets.row(ui, "@person " .. person.number, x, y, w, 54)
        People.face(ui, person, x + 26, y + 26, 17)
        ui:text(person.name, x + 54, y + 17, 17, ui.theme.ink, w - 170, nil, "bold")
        local about = person.number .. (person.marks ~= "" and "  ·  " .. person.marks:gsub(",", ", ") or "")
        ui:text(about, x + 54, y + 37, 14, ui.theme.soft, w - 170)
        if person.dead then Parts.chips(ui, {{label = "Verstorben"}}, x + w - 106, y + 13, 106)
        elseif person.wanted then Parts.chips(ui, {{label = "Gesucht", color = ui.theme.danger}}, x + w - 90, y + 13, 90) end
    end
end

function Search.draw(ui, a, c)
    local page = c.page
    page.search = page.search or Field.new(Kinds.title)
    local top = Parts.field(ui, c, "search", page.search, a.x, a.y, a.w, 1, "Name, Nummer oder Merkmal suchen") + 8
    local list = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then return Parts.empty(ui, list, "Niemand gefunden", "Prüfe die Schreibweise.") end
    Widgets.list(ui, c.hud, c.data.rows, top, a.y + a.h - 6, 54, row(ui, c), a.x, a.w)
    Parts.more(ui, a, c.data)
end

function Search.press(verb, value, c)
    if verb == "search" then c.page.focus = c.page.search return end
    if verb ~= "person" or not c.data then return end
    for _, person in ipairs(c.data.rows) do
        if person.number == value then
            c.page.pick(person)
            return c:back()
        end
    end
end

return Search
