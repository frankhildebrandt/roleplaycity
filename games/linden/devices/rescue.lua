-- Emergency calls to the police and the clinic. People on duty also find the open calls of their department here.
local Cases = require("games.linden.social.cases")
local Ranks = require("games.linden.duty.ranks")
local Phonebook = require("games.linden.social.phonebook")
local Text = require("games.linden.social.text")
local Field = require("games.linden.devices.field")
local Widgets = require("games.linden.devices.widgets")
local Rescue = {title = "Notruf", icon = "rescue", color = 0xb0433a}

local function sheet(hud, view)
    local state = hud:sheet("rescue")
    local department = Ranks.department(view.me.state.duty)
    if state.department ~= department then state.department, state.tab = department, department and 1 or 2 end
    state.tab = state.tab or 2
    return state
end

-- The draft stays with the inbox, which learns whether the call arrived.
local function draft(inbox)
    inbox.alarm = inbox.alarm or {text = Field.new(Text.limit)}
    return inbox.alarm
end

function Rescue.open(view, hud)
    sheet(hud, view)
    hud:send("cases")
end

function Rescue.badge(inbox)
    local open = 0
    for _, case in ipairs(inbox.cases) do if not case.helper then open = open + 1 end end
    return open
end

function Rescue.field(hud, view)
    local alarm = draft(view.inbox)
    return sheet(hud, view).tab == 2 and not alarm.pending and alarm.text
end

local function crew(count)
    if not count then return "..." end
    return count == 0 and "Niemand im Dienst" or count == 1 and "Eine Person im Dienst" or count .. " im Dienst"
end

local function form(ui, view, top, time)
    local inbox = view.inbox
    local alarm = draft(inbox)
    local x, w = Widgets.column(ui, 420)
    local width = (w - 10) / 2
    for i, name in ipairs(Cases.departments) do
        local left, chosen = x + (i - 1) * (width + 10), alarm.department == i
        local hot = ui:area("@to " .. i, left, top, width, 66)
        overlay.rect(left, top, width, 66, 14, chosen and (i == 1 and 0x24588a or 0xb0433a) or hot and ui.theme.hover or ui.theme.panel)
        ui:text(name, left + width / 2, top + 24, 20, chosen and 0xffffff or ui.theme.ink, width - 12, "center", "bold")
        ui:text(crew(inbox.crew and inbox.crew[i]), left + width / 2, top + 47, 14, chosen and 0xffffff or ui.theme.soft,
            width - 10, "center")
    end
    local y = Field.draw(ui, alarm.text, x, top + 78, w, 4, "Was ist passiert?", time)
    ui:text("Dein Standort wird mitgeschickt.", ui.w / 2, y + 17, 15, ui.theme.soft, w, "center")
    local ready = alarm.department and Text.valid(alarm.text.value) and not alarm.pending
    ui:button("@send", alarm.pending and "Wird gesendet ..." or "Notruf absetzen", x, y + 34, w, 46,
        ready and ui.theme.danger or ui.theme.quiet, not ready and ui.theme.soft or nil)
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
        ui:button("@call " .. case.id, "Anrufen", x + 20 + width, y + 89, width, 30, ui.theme.quiet, ui.theme.ink)
        if case.helper then ui:button("@solve " .. case.id, "Erledigt", x + 30 + 2 * width, y + 89, width, 30)
        else ui:button("@take " .. case.id, "Übernehmen", x + 30 + 2 * width, y + 89, width, 30) end
    end
end

function Rescue.draw(ui, view, hud, time)
    local state, top = sheet(hud, view), 100
    if state.department then top = Widgets.tabs(ui, {"Einsätze", "Notruf"}, state.tab, 97) end
    if state.tab == 2 then return form(ui, view, top, time) end
    if #view.inbox.cases == 0 then
        return Widgets.empty(ui, "Alles ruhig", "Neue Notrufe erscheinen hier.", top + 60)
    end
    Widgets.list(ui, hud, view.inbox.cases, top, ui.h - 40, 134, Rescue.entry(ui))
end

local function find(inbox, id)
    for _, case in ipairs(inbox.cases) do if case.id == id then return case end end
end

local function send(view, hud)
    local alarm = draft(view.inbox)
    if alarm.pending or not alarm.department or not Text.valid(alarm.text.value) then return end
    alarm.pending = true
    hud:send(("alarm %d %s"):format(alarm.department, Text.trim(alarm.text.value)))
end

function Rescue.press(action, view, hud)
    local verb, value = action:match("^(%a+) ?(%d*)$")
    value = tonumber(value)
    local case = value and find(view.inbox, value)
    if verb == "tab" then sheet(hud, view).tab, hud.scroll = value, 0
    elseif verb == "to" then draft(view.inbox).department = value
    elseif verb == "send" then send(view, hud)
    elseif not case then return
    elseif verb == "map" then hud:show("map", view, nil, {x = case.x, z = case.z, name = "Notruf " .. case.name})
    elseif verb == "call" and Phonebook.open(view.inbox, case.number) then hud:send("call " .. case.number)
    elseif verb == "take" or verb == "solve" then hud:send(verb .. " " .. case.id) end
end

Rescue.submit = send
return Rescue
