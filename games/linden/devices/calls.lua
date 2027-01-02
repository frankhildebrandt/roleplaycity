-- The telephone app: past calls and a keypad for numbers that are not in the contact book.
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Icons = require("games.linden.devices.icons")
local Field = require("games.linden.devices.field")
local Widgets = require("games.linden.devices.widgets")
local Calls = {title = "Telefon", icon = "call", color = 0x1b8c63}
local keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "<"}

local function sheet(hud)
    local state = hud:sheet("calls")
    state.tab, state.number = state.tab or 1, state.number or Field.new(6, {only = "%d"})
    return state
end

function Calls.open(view, hud)
    view.inbox.missed = 0
    sheet(hud)
end

function Calls.badge(inbox) return inbox.missed end

function Calls.field(hud)
    local state = sheet(hud)
    return state.tab == 2 and state.number
end

local function entry(ui, inbox)
    return function(call, x, y, w)
        local contact = Phonebook.find(inbox, call.number) or {number = call.number, name = call.number}
        local booth = Phonebook.booth(call.number)
        Widgets.row(ui, not booth and (Phonebook.hotline(call.number) and "rescue" or "contact " .. call.number), x, y, w - 46, 58)
        People.face(ui, contact, x + 24, y + 28, 19)
        ui:text(contact.name, x + 53, y + 19, 18, call.missed and ui.theme.danger or ui.theme.ink, w - 108, nil, "bold")
        local kind = call.missed and "Verpasst" or call.out and "Ausgehend" or "Eingehend"
        local length = call.seconds and ("  ·  %d:%02d"):format(math.floor(call.seconds / 60), call.seconds % 60) or ""
        ui:text(kind .. "  ·  " .. Widgets.age(call.at) .. length, x + 53, y + 40, 15, ui.theme.soft, w - 108)
        if not booth then Icons.round(ui, "@call " .. call.number, "call", x + w - 21, y + 28, 17, ui.theme.primary) end
    end
end

-- Nobody can call back or block a single booth, so this turns off all of them.
local function booths(ui, inbox)
    local x, w = Widgets.column(ui)
    Widgets.quiet(ui, "@booths", "Anrufe aus Telefonzellen   ·   " .. (inbox.boothless and "Aus" or "An"), x, ui.h - 82, w, 38)
end

local function keypad(ui, view, state, top)
    local number, middle = state.number.value, ui.w / 2
    local known = view.inbox.contacts[number]
    local shown = number == "" and "Nummer wählen" or number
    ui:text(shown, middle, top + 14, number == "" and 21 or 34, number == "" and ui.theme.soft or ui.theme.ink, 260, "center", "bold")
    ui:text(known and known.name ~= number and known.name or number == view.inbox.number and "Das ist deine Nummer" or "",
        middle, top + 42, 16, ui.theme.soft, 260, "center")
    local step = math.min(66, (ui.h - top - 150) / 4)
    for i, label in ipairs(keys) do
        local x = middle + ((i - 1) % 3 - 1) * 78
        local y = top + 62 + step / 2 + math.floor((i - 1) / 3) * step
        if label == "<" then Icons.round(ui, "@erase", "back", x, y, 22, ui.theme.paper, ui.theme.soft)
        elseif label ~= "" then
            local hot = ui:area("@key " .. label, x - 32, y - step / 2, 64, step)
            overlay.circle(x, y, math.min(28, step / 2 - 2), hot and ui.theme.quiet or ui.theme.field)
            ui:text(label, x, y, 26, ui.theme.ink, 40, "center", "bold")
        end
    end
    local ready = #number == 6 and number ~= view.inbox.number
    Icons.round(ui, "@dial", "call", middle, ui.h - 62, 26, ready and 0x298659 or ui.theme.quiet)
    if ready then Icons.round(ui, "@write", "messages", middle - 78, ui.h - 62, 21, ui.theme.round, ui.theme.accent) end
    if ready then Icons.round(ui, "contact " .. number, "contacts", middle + 78, ui.h - 62, 21, ui.theme.round, ui.theme.accent) end
end

function Calls.draw(ui, view, hud)
    local state, inbox = sheet(hud), view.inbox
    local top = Widgets.tabs(ui, {"Anrufe", "Tasten"}, state.tab, 97)
    if state.tab == 2 then return keypad(ui, view, state, top) end
    booths(ui, inbox)
    if #inbox.calls == 0 then return Widgets.empty(ui, "Noch keine Anrufe", "Wähle unter Tasten eine Nummer.", top + 60) end
    Widgets.list(ui, hud, inbox.calls, top, ui.h - 88, 58, entry(ui, inbox))
end

local function start(view, hud, message)
    if view.inbox.call then return hud:show("call", view) end
    hud:send(message)
end

local function dial(view, hud, number)
    if Phonebook.open(view.inbox, number) then start(view, hud, "call " .. number) end
end

-- Call somebody from the list again.
local function redial(view, hud, number)
    if Phonebook.hotline(number) then return start(view, hud, "ring " .. number) end
    dial(view, hud, number)
end

function Calls.press(action, view, hud)
    local state = sheet(hud)
    local verb, value = action:match("^(%a+) ?(%d*)$")
    if verb == "tab" then state.tab, hud.scroll = tonumber(value), 0
    elseif verb == "key" and #state.number.value < 6 then state.number.value = state.number.value .. value
    elseif verb == "booths" then hud:send("booth allow " .. (view.inbox.boothless and 1 or 0))
    elseif verb == "erase" then state.number.value = state.number.value:sub(1, -2)
    elseif verb == "call" then redial(view, hud, value)
    elseif verb == "dial" then dial(view, hud, state.number.value)
    elseif verb == "write" and Phonebook.open(view.inbox, state.number.value) then
        hud:show("thread", view, state.number.value)
    end
end

function Calls.submit(view, hud)
    Calls.press("dial", view, hud)
end

return Calls
