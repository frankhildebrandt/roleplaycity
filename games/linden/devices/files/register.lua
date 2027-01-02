-- The registers of the police: every car with its keeper and every firearm with its owner.
local Field = require("games.linden.devices.field")
local Firearms = require("games.linden.police.firearms")
local Kinds = require("games.linden.records.kinds")
local Parts = require("games.linden.devices.files.parts")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Register = {patient = true}

function Register.place(page) return page.kind or "cars" end

function Register.request(page)
    return Register.place(page) .. " " .. (Text.trim(page.search and page.search.value or "") or "")
end

local function line(ui, x, y, w, title, about, chips, person)
    Widgets.row(ui, person and person ~= "" and "@person " .. person or nil, x, y, w, 54)
    local room = w - 20
    for i = #chips, 1, -1 do
        local width = ui.fonts.bold:width(chips[i].label, 15, 0) + 22
        room = room - width - 6
        Parts.chips(ui, {chips[i]}, x + room + 12, y + 13, width)
    end
    ui:text(title, x + 10, y + 17, 17, ui.theme.ink, room - 10, nil, "bold")
    ui:text(about, x + 10, y + 37, 14, ui.theme.soft, room - 10)
end

local keepers = {job = "Fuhrpark %s", rent = "Gemietet von %s", key = "Schlüssel bei %s", owner = "Halter %s"}
local draw = {}

function draw.cars(ui, car, x, y, w)
    local chips = {}
    if car.wanted then chips[1] = {label = "Gesucht", color = ui.theme.danger} end
    if car.yard then chips[#chips + 1] = {label = "Abgeschleppt", color = 0x8a5a1c} end
    if car.sales > 0 then
        local label = car.sales == 1 and "1 Halterwechsel" or car.sales .. " Halterwechsel"
        table.insert(chips, 1, {label = label, id = "keepers " .. car.plate})
    end
    local about = keepers[car.role] and keepers[car.role]:format(car.name) or "Kein Halter bekannt"
    line(ui, x, y, w, car.plate .. "   " .. car.model, about .. (car.yard and "  ·  " .. car.yard or ""), chips, car.number)
end

function draw.arms(ui, arm, x, y, w)
    local held = arm.state == Firearms.held
    line(ui, x, y, w, arm.serial .. "   " .. arm.model,
        table.concat({arm.name ~= "" and arm.name or "Ohne Besitzer", Firearms.states[arm.state], Widgets.age(arm.at)}, "  ·  "),
        held and not arm.licensed and {{label = "Ohne Waffenschein", color = ui.theme.danger}} or {}, arm.owner)
end

local hints = {cars = "Kennzeichen, Modell oder Halter suchen", arms = "Seriennummer, Waffe oder Name suchen"}

function Register.draw(ui, a, c)
    local page, kind = c.page, Register.place(c.page)
    page.search = page.search or Field.new(Kinds.title)
    local top = Parts.chips(ui, {{label = "Fahrzeuge", id = "kind cars", on = kind == "cars"},
        {label = "Waffen", id = "kind arms", on = kind == "arms"}}, a.x, a.y, a.w) + 2
    top = Parts.field(ui, c, "search", page.search, a.x, top, a.w, 1, hints[kind]) + 8
    local list = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then return Parts.empty(ui, list, "Nichts gefunden", "Prüfe die Schreibweise.") end
    Widgets.list(ui, c.hud, c.data.rows, top, a.y + a.h - 6, 54, function(...) draw[kind](ui, ...) end, a.x, a.w)
    Parts.more(ui, a, c.data)
end

function Register.press(verb, value, c)
    if verb == "search" then c.page.focus = c.page.search
    elseif verb == "keepers" then c:go({name = "keepers", plate = value})
    elseif verb == "kind" and draw[value] then c.page.kind, c.page.search, c.page.focus, c.hud.scroll = value, nil, nil, 0 end
end

return Register
