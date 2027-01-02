-- Everything about one number: reach it, pay it, pass it on, give it a name, block or delete it.
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Field = require("games.linden.devices.field")
local Icons = require("games.linden.devices.icons")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Contact = {title = "Kontakt"}

local function sheet(hud)
    return hud:sheet("contact")
end

function Contact.open(view, hud, from)
    Phonebook.open(view.inbox, hud.number)
    local state = sheet(hud)
    if from.app ~= "contact" and from.app ~= "bank" then state.from = from end
    state.mode, state.name = nil, nil
end

-- Return to where the number came from: the contact book, a conversation, a call or an ad.
function Contact.back(hud)
    local state = sheet(hud)
    if state.mode == "share" then return "contact", hud.number end
    if state.from then return state.from.app, state.from.number end
    return "contacts"
end

function Contact.field(hud) return sheet(hud).name end

local function quick(ui, person, y)
    local actions = {{"dial", "call", "Anrufen"}, {"thread " .. person.number, "messages", "Schreiben"},
                     {"@pay", "steps", "Geld"}, {"@share", "send", "Teilen"}}
    if person.stranger then actions = {actions[1], actions[2]} end
    for i, action in ipairs(actions) do
        local x = ui.w / 2 + (i - (#actions + 1) / 2) * 72
        Icons.round(ui, action[1], action[2], x, y, 23, ui.theme.primary)
        ui:text(action[3], x, y + 37, 15, ui.theme.ink, 70, "center")
    end
end

local function naming(ui, state, x, y, w, time)
    y = Field.draw(ui, state.name, x, y, w, 1, "Name", time) + 10
    Widgets.quiet(ui, "@cancel", "Abbrechen", x, y, (w - 10) / 2, 42)
    ui:button("@save", "Speichern", x + (w + 10) / 2, y, (w - 10) / 2, 42)
end

-- The conversation and the contact are deleted separately, each after a second tap.
local function removal(ui, person, state, x, y, w)
    local list = {}
    if #person.history > 0 then list[1] = {"wipe", "Verlauf löschen", "Nur bei dir löschen"} end
    if not person.stranger then list[#list + 1] = {"delete", "Kontakt löschen", "Wirklich löschen"} end
    local width = (w - (#list - 1) * 10) / #list
    for i, item in ipairs(list) do
        local left = x + (i - 1) * (width + 10)
        if state.mode == item[1] then ui:button("@" .. item[1], item[3], left, y, width, 42, ui.theme.danger)
        else Widgets.quiet(ui, "@ask " .. item[1], item[2], left, y, width, 42) end
    end
end

local function manage(ui, person, state, x, y, w)
    ui:button("@name", person.stranger and "Kontakt speichern" or "Umbenennen", x, y, w, 42,
        not person.stranger and ui.theme.quiet or nil, not person.stranger and ui.theme.ink or nil)
    Widgets.quiet(ui, "@block", person.blocked and "Blockierung aufheben" or "Nummer blockieren", x, y + 50, w, 42)
    removal(ui, person, state, x, y + 100, w)
end

local function recipients(ui, view, hud)
    ui:text("An wen soll der Kontakt gehen?", ui.w / 2, 106, 17, ui.theme.soft, ui.w - 30, "center")
    local list = {}
    for _, person in ipairs(Phonebook.sorted(view.inbox)) do
        if not person.blocked and person.number ~= hud.number then list[#list + 1] = person end
    end
    if #list == 0 then return Widgets.empty(ui, "Keine anderen Kontakte", "Dafür brauchst du eine zweite Nummer.", 170) end
    Widgets.list(ui, hud, list, 124, ui.h - 40, 58, function(person, x, y, w)
        Widgets.row(ui, "@card " .. person.number, x, y, w, 58)
        People.face(ui, person, x + 24, y + 28, 19)
        ui:text(person.name, x + 53, y + 28, 18, ui.theme.ink, w - 60, nil, "bold")
    end)
end

function Contact.draw(ui, view, hud, time)
    local person, state = view.inbox.contacts[hud.number], sheet(hud)
    if not person then return Widgets.empty(ui, "Unbekannte Nummer", "Der Eintrag ist nicht mehr da.", 170) end
    if state.mode == "share" then return recipients(ui, view, hud) end
    local x, w = Widgets.column(ui, 420)
    People.face(ui, person, ui.w / 2, 141, 38)
    ui:text(person.name, ui.w / 2, 198, 25, ui.theme.ink, w, "center", "bold")
    local status = person.blocked and "Blockiert" or person.slot and "Erreichbar"
        or person.stranger and "Nicht gespeichert" or "Nicht erreichbar"
    ui:text(person.number .. "   ·   " .. status, ui.w / 2, 224, 16, ui.theme.soft, w, "center")
    quick(ui, person, 268)
    if state.name then naming(ui, state, x, 330, w, time) else manage(ui, person, state, x, 330, w) end
end

local function rename(hud, person)
    local value = Text.trim(sheet(hud).name.value)
    if not Text.valid(value) then return end
    hud:send("save " .. person.number .. " " .. value)
    sheet(hud).name = nil
end

function Contact.press(action, view, hud)
    local person, state = view.inbox.contacts[hud.number], sheet(hud)
    if not person then return end
    local target = action:match("^card (%d+)$")
    if target then
        hud:send("card " .. target .. " " .. person.number)
        return hud:show("thread", view, target)
    end
    if action == "name" then state.name = Field.new(32, {value = person.stranger and "" or person.name})
    elseif action == "cancel" then state.name = nil
    elseif action == "save" then rename(hud, person)
    elseif action == "block" then hud:send("block " .. person.number .. (person.blocked and " 0" or " 1"))
    elseif action:match("^ask ") then state.mode = action:sub(5)
    elseif action == "wipe" then
        state.mode = nil
        hud:send("wipe " .. person.number)
    elseif action == "share" then state.mode, hud.scroll = "share", 0
    elseif action == "pay" then hud:show("bank", view, person.number)
    elseif action == "delete" then
        hud:send("forget " .. person.number)
        hud:show("contacts", view)
    end
end

function Contact.submit(view, hud)
    Contact.press("save", view, hud)
end

return Contact
