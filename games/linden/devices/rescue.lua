-- The hotlines of the police, the clinic and all other jobs: leave a message or call. Whoever answers a hotline finds its
-- messages here.
local Own = require("games.linden.jobs.own")
local Phonebook = require("games.linden.social.phonebook")
local Text = require("games.linden.social.text")
local Field = require("games.linden.devices.field")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Rescue = {title = "Notruf", kind = "Hotlines der Dienste", label = "Notruf", icon = "rescue", color = 0xb0433a}

-- The first tab belongs to the people who may answer a hotline during their shift.
local function sheet(hud, view)
    local state, crew = hud:sheet("rescue"), Own.may(view, "hotline")
    if state.crew ~= crew then state.crew, state.tab = crew, crew and 1 or 2 end
    return state
end

-- The draft stays with the inbox, which learns whether the message arrived.
local function draft(inbox)
    inbox.alarm = inbox.alarm or {text = Field.new(Text.limit)}
    return inbox.alarm
end

local function chosen(inbox)
    local number = inbox.alarm and inbox.alarm.line
    for _, line in ipairs(inbox.lines or {}) do if line.number == number then return line end end
end

function Rescue.open(view, hud)
    sheet(hud, view)
    hud:send("cases")
end

function Rescue.back(hud, view)
    local alarm = draft(view.inbox)
    if sheet(hud, view).tab == 1 or not alarm.line then return "home" end
    alarm.line = nil
    return "rescue"
end

function Rescue.badge(inbox)
    local open = 0
    for _, case in ipairs(inbox.cases) do if not case.helper then open = open + 1 end end
    return open
end

function Rescue.field(hud, view)
    return sheet(hud, view).tab == 2 and chosen(view.inbox) and not draft(view.inbox).pending and view.inbox.alarm.text or nil
end

local function crew(count)
    return count == 0 and "Gerade niemand erreichbar" or count == 1 and "Eine Person erreichbar" or count .. " Leute erreichbar"
end

local function lines(ui, view, hud, top)
    local list = view.inbox.lines
    if not list then return Widgets.empty(ui, "Einen Moment", "Die Hotlines werden geladen.", top + 60) end
    if #list == 0 then return Widgets.empty(ui, "Keine Hotline", "Gerade bietet niemand eine an.", top + 60) end
    Widgets.list(ui, hud, list, top, ui.h - 40, 62, function(line, x, y, w)
        Widgets.row(ui, "@to " .. line.number, x, y, w, 62)
        overlay.circle(x + 16, y + 30, 6, line.count > 0 and 0x3f9a6a or ui.theme.quiet)
        ui:text(line.name, x + 34, y + 20, 19, ui.theme.ink, w - 70, nil, "bold")
        ui:text(crew(line.count), x + 34, y + 42, 15, ui.theme.soft, w - 70)
        Icons.draw("next", x + w - 16, y + 30, 16, ui.theme.soft)
    end)
end

local function form(ui, view, line, top, time)
    local alarm = view.inbox.alarm
    local x, w = Widgets.column(ui, 420)
    ui:text(line.name, x + 2, top + 12, 21, ui.theme.ink, w - 4, nil, "bold")
    ui:text(crew(line.count), x + 2, top + 36, 15, ui.theme.soft, w - 4)
    local ring = line.count > 0 and not view.inbox.call
    ui:button("@ring", "Anrufen", x, top + 54, w, 46, not ring and ui.theme.quiet or nil, not ring and ui.theme.soft or nil)
    local y = Field.draw(ui, alarm.text, x, top + 114, w, 4, "Oder schreib, was passiert ist.", time)
    ui:text("Dein Standort wird mitgeschickt.", ui.w / 2, y + 17, 15, ui.theme.soft, w, "center")
    local ready = Text.valid(alarm.text.value) and not alarm.pending
    ui:button("@send", alarm.pending and "Wird gesendet ..." or "Nachricht senden", x, y + 34, w, 46,
        ready and ui.theme.danger or ui.theme.quiet, not ready and ui.theme.soft or nil)
end

-- Whoever has not signed on yet gets no messages. The files show the same.
function Rescue.signing(ui, x, y, w)
    ui:text("Du bist nicht angemeldet", x + w / 2, y + 70, 19, ui.theme.ink, w - 20, "center", "bold")
    ui:text("Angemeldet bekommst du Anrufe und Nachrichten.", x + w / 2, y + 98, 16, ui.theme.soft, w - 20, "center")
    local width = math.min(w, 280)
    ui:button("@desk 1", "An der Hotline anmelden", x + (w - width) / 2, y + 122, width, 46)
end

-- One open call as a row of a list. The files use the same.
function Rescue.entry(ui)
    return function(case, x, y, w)
        overlay.rect(x, y, w, 126, 14, ui.theme.panel)
        ui:text(case.name, x + 12, y + 17, 18, ui.theme.ink, w - 110, nil, "bold")
        ui:text(Widgets.age(case.at), x + w - 12, y + 17, 15, ui.theme.soft, 90, "right")
        local lines = Text.wrap(case.text, ui.fonts.body, 16, w - 28)
        if lines[3] then lines[2] = Text.short(lines[2] .. lines[3], Text.length(lines[2])) end
        for i = 1, math.min(2, #lines) do ui:text(lines[i], x + 12, y + 39 + (i - 1) * 19, 16, ui.theme.ink, w - 22) end
        ui:text(case.helper and "Übernommen von " .. case.helper or "Noch offen", x + 12, y + 77, 14,
            case.helper and ui.theme.accent or ui.theme.danger, w - 22, nil, "bold")
        local width = (w - 40) / 3
        ui:button("@map " .. case.id, "Karte", x + 10, y + 89, width, 30, ui.theme.quiet, ui.theme.ink)
        if case.number ~= "0" then
            ui:button("@call " .. case.id, "Anrufen", x + 20 + width, y + 89, width, 30, ui.theme.quiet, ui.theme.ink)
        end
        if case.helper then ui:button("@solve " .. case.id, "Erledigt", x + 30 + 2 * width, y + 89, width, 30)
        else ui:button("@take " .. case.id, "Übernehmen", x + 30 + 2 * width, y + 89, width, 30) end
    end
end

local function desk(ui, view, hud, top)
    local x, w = Widgets.column(ui)
    if not view.inbox.hotline then return Rescue.signing(ui, x, top, w) end
    Widgets.quiet(ui, "@desk 0", "Von der Hotline abmelden", x, top, w, 34)
    if #view.inbox.cases == 0 then return Widgets.empty(ui, "Alles ruhig", "Neue Nachrichten erscheinen hier.", top + 96) end
    Widgets.list(ui, hud, view.inbox.cases, top + 44, ui.h - 40, 134, Rescue.entry(ui))
end

function Rescue.draw(ui, view, hud, time)
    local state, top = sheet(hud, view), 97
    if state.crew then top = Widgets.tabs(ui, {"Meine Hotline", "Notruf"}, state.tab, top) end
    if state.tab == 1 then return desk(ui, view, hud, top) end
    local line = chosen(view.inbox)
    if line then form(ui, view, line, top, time) else lines(ui, view, hud, top) end
end

local function find(inbox, id)
    for _, case in ipairs(inbox.cases) do if case.id == id then return case end end
end

local function send(view, hud)
    local alarm, line = draft(view.inbox), chosen(view.inbox)
    if alarm.pending or not line or not Text.valid(alarm.text.value) then return end
    alarm.pending = true
    hud:send(("alarm %d %s"):format(line.number, Text.trim(alarm.text.value)))
end

local presses = {}

function presses.tab(value, view, hud) sheet(hud, view).tab, hud.scroll = value, 0 end
function presses.to(value, view, hud) draft(view.inbox).line, hud.scroll = value, 0 end
function presses.desk(value, _, hud) hud:send("desk " .. value) end
function presses.send(_, view, hud) send(view, hud) end

function presses.ring(_, view, hud)
    local line = chosen(view.inbox)
    if line and line.count > 0 and not view.inbox.call then hud:send("ring " .. line.number) end
end

function Rescue.press(action, view, hud)
    local verb, value = action:match("^(%a+) ?(%d*)$")
    value = tonumber(value)
    if presses[verb] then return presses[verb](value, view, hud) end
    local case = value and find(view.inbox, value)
    if not case then return end
    if verb == "map" then hud:show("map", view, nil, {x = case.x, z = case.z, name = "Hotline " .. case.name})
    elseif verb == "call" and Phonebook.open(view.inbox, case.number) then hud:send("call " .. case.number)
    elseif verb == "take" or verb == "solve" then hud:send(verb .. " " .. case.id) end
end

Rescue.submit = send
return Rescue
