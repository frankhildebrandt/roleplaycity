-- Everything the own department knows about a person.
local Kinds = require("games.linden.records.kinds")
local Field = require("games.linden.devices.field")
local Licences = require("games.linden.police.licences")
local People = require("games.linden.devices.people")
local Restraint = require("games.linden.police.restraint")
local Widgets = require("games.linden.devices.widgets")
local Wire = require("games.linden.records.wire")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local Person = {}

function Person.request(page) return "person " .. page.number end
function Person.place() return "person" end

-- Licences and registered weapons. Changing a licence takes a second tap. The dead get none any more, and no fine.
local function paper(ui, c, licence, x, y, w)
    local free = c:may("licence") and c.page.number ~= c.view.inbox.number and not c.data.died
    local state = licence.valid and "gültig" or licence.at and "entzogen" or "nicht erteilt"
    if licence.at then state = ("%s  ·  %s, %s"):format(state, licence.officer, Widgets.age(licence.at)) end
    Widgets.row(ui, nil, x, y, w, 42)
    ui:text(Licences[licence.key].name, x + 10, y + 20, 17, ui.theme.ink, 130, nil, "bold")
    ui:text(state, x + 146, y + 20, 15, licence.valid and ui.theme.accent or ui.theme.danger, w - 280)
    if free then
        Parts.confirm(ui, c, ("licence %s %d"):format(licence.key, licence.valid and 0 or 1),
            licence.valid and "Entziehen" or "Erteilen", x + w - 118, y + 5, 110, 31)
    end
end

local places = {[0] = "nicht auf der Insel", "im Bereich", "außerhalb"}

-- The ankle monitor with a smaller and a larger radius beside it.
local function monitor(ui, c, tag, x, y, w)
    local step, free = Restraint.step(tag.radius), c:may("arrest") and c.page.number ~= c.view.inbox.number
    Widgets.row(ui, nil, x, y, w, 42)
    ui:text("Fußfessel", x + 10, y + 20, 17, ui.theme.ink, 130, nil, "bold")
    ui:text(("%s  ·  %d m um %s"):format(places[tag.state], tag.radius, tag.place), x + 146, y + 20, 15,
        tag.state == 2 and ui.theme.danger or ui.theme.soft, w - 250)
    for i, sign in ipairs({"-", "+"}) do
        local radius = step and Restraint.radii[step + 2 * i - 3]
        if free and radius then Widgets.quiet(ui, "@radius " .. radius, sign, x + w - 88 + (i - 1) * 42, y + 5, 38, 31) end
    end
end

local function weapon(ui, arm, x, y, w)
    Widgets.row(ui, nil, x, y, w, 42)
    ui:text(arm.name, x + 10, y + 20, 17, ui.theme.ink, 130, nil, "bold")
    ui:text("Seriennummer " .. arm.serial, x + 146, y + 20, 15, ui.theme.soft, w - 160)
end

local function buttons(ui, c, x, y, w)
    local list = {{"note", "Merkmale und Notiz"}, {"report", "Bericht schreiben"}}
    if c.department == 2 then list[2] = {"journal", "Behandlung eintragen"} end
    if c.department == 1 and c:may("ticket") and c.page.number ~= c.view.inbox.number and not c.data.died then list[3] = {"ticket", "Bescheid ausstellen"} end
    if c.department == 1 and c:may("calls") then list[#list + 1] = {"calls", "Anrufliste"} end
    local width = (w - (#list - 1) * 8) / #list
    for i, entry in ipairs(list) do Widgets.quiet(ui, "@" .. entry[1], entry[2], x + (i - 1) * (width + 8), y, width, 36) end
    return y + 46
end

function Person.draw(ui, a, c)
    local data = c.data
    if not data then return Parts.loading(ui, a) end
    People.face(ui, data, a.x + 25, a.y + 25, 24)
    ui:text(data.name, a.x + 62, a.y + 15, 22, ui.theme.ink, a.w - 170, nil, "bold")
    local died = data.died and "Verstorben " .. Widgets.age(data.died) .. "  ·  " or ""
    ui:text(died .. "Telefon " .. data.number, a.x + 62, a.y + 38, 15, ui.theme.soft, a.w - 170)
    if data.wanted then Parts.chips(ui, {{label = "Gesucht", color = ui.theme.danger}}, a.x + a.w - 84, a.y + 11, 90) end
    local top = buttons(ui, c, a.x, a.y + 62, a.w)
    local area = {x = a.x, y = top, w = a.w, h = a.y + a.h - top}
    Parts.scroll(ui, area, c, function(y)
        local marks = {}
        for _, name in ipairs(data.marks ~= "" and Wire.split(data.marks, ",") or {}) do marks[#marks + 1] = {label = name, on = true} end
        y = Parts.chips(ui, marks, a.x, y, a.w)
        if data.notes ~= "" then y = Parts.wrapped(ui, data.notes, a.x + 2, y, a.w - 8, 16) + 10 end
        local entries = 0
        for _, row in ipairs(data.rows) do
            if row.monitor then monitor(ui, c, row.monitor, a.x, y, a.w)
            elseif row.licence then paper(ui, c, row.licence, a.x, y, a.w)
            elseif row.arm then weapon(ui, row.arm, a.x, y, a.w)
            else entries = entries + 1 end
            if row.monitor or row.licence or row.arm then y = y + 42 end
        end
        if entries == 0 then
            ui:text("Keine Einträge.", a.x + 2, y + 18, 16, ui.theme.soft, a.w)
            return y + 36
        end
        for _, row in ipairs(data.rows) do
            if row.ticket then Parts.ticket(ui, c, row.ticket, a.x, y, a.w)
            elseif row.record then Parts.record(ui, row.record, a.x, y, a.w) end
            if row.ticket or row.record then y = y + 58 end
        end
        return y
    end)
end

local function about(form, data)
    local draft = Draft.new(form)
    draft.subject = {id = data.number, name = data.name}
    return draft
end

function Person.press(verb, value, c, action)
    local data = c.data
    if not data or data.number ~= c.page.number then return end
    if verb == "report" or verb == "journal" then c:write(about(Kinds.choices(verb, c.department)[1], data))
    elseif verb == "ticket" then c:go({name = "ticket", person = {number = data.number, name = data.name}})
    elseif verb == "calls" then
        c.files.answers.calls = nil
        c:go({name = "phone", number = data.number, person = data.name})
    elseif verb == "licence" and c:sure(action) then c:send("licence " .. data.number .. " " .. value)
    elseif verb == "radius" then c:send("radius " .. data.number .. " " .. value)
    elseif verb == "void" and c:sure(action) then c:send("void " .. value)
    elseif verb == "note" then
        local marks = {}
        for _, name in ipairs(data.marks ~= "" and Wire.split(data.marks, ",") or {}) do marks[name] = true end
        c:go({name = "note", number = data.number, person = data.name, marks = marks, text = Field.new(Kinds.notes, {value = data.notes})})
    end
end

return Person
