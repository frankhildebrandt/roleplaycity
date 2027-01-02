local Text = require("games.linden.social.text")
local Phonebook = require("games.linden.social.phonebook")
local Icons = require("games.linden.devices.icons")
local People = {}
local colors = {0x24776a, 0xb95b3a, 0x6e5f87, 0x226089, 0x73524b}

function People.face(ui, person, x, y, radius)
    local color = colors[tonumber(person.number or "0") % #colors + 1]
    overlay.circle(x, y, radius, color)
    ui:text(person.name:match("^.?[\128-\191]*"):upper(), x, y, radius * 1.14, 0xffffff, radius * 1.3, "center", "bold")
end

local function personal(ui, view, x, top, w)
    local name = view.inbox.profile or view.name
    local me = {name = name ~= "" and name or view.inbox.number or "-", number = view.inbox.number}
    overlay.rect(x, top, w, 114, 16, ui.theme.panel)
    if ui:area("profile", x, top, w, 60) then overlay.rect(x, top, w, 60, 16, ui.theme.hover) end
    People.face(ui, me, x+37, top+32, 21)
    ui:text(me.name, x+70, top+22, 19, ui.theme.ink, w-85, nil, "bold")
    ui:text("Meine Nummer   " .. (me.number or "-"), x+70, top+43, 16, ui.theme.soft, w-85)
    ui:button("airshare", "Mit AirShare tauschen", x+12, top+65, w-24, 37)
    return top + 134
end

local function summary(contact, messages)
    local last = messages and contact.history[#contact.history]
    if last then return last.text or last.status or last.card and "Kontakt " .. last.name or "Standort" end
    return contact.number .. (contact.blocked and "  ·  Blockiert" or not contact.slot and "  ·  Nicht erreichbar" or "")
end

-- Every conversation of this session, the latest first.
local function conversations(inbox)
    local list = {}
    for _, contact in ipairs(inbox.order) do
        if #contact.history > 0 then list[#list + 1] = contact end
    end
    return list
end

local function row(ui, item, messages, x, y, w)
    local id = (messages and "thread " or "contact ") .. item.number
    if ui:area(id, x, y, w, 60) then overlay.rect(x, y, w, 60, 12, ui.theme.hover) end
    People.face(ui, item, x+26, y+29, 21)
    ui:text(item.name, x+57, y+19, 19, ui.theme.ink, w-93, nil, "bold")
    local note = summary(item, messages)
    if ui.fonts.body:width(note, 16, 0) > w-94 then
        note = Text.wrap(note, ui.fonts.body, 16, w-110)[1] .. "..."
    end
    ui:text(note, x+57, y+40, 16, ui.theme.soft, w-90)
    if messages then Icons.badge(ui, item.unread, x+w-16, y+27)
    else Icons.round(ui, "thread " .. item.number, "messages", x+w-21, y+29, 16, ui.theme.round, ui.theme.accent) end
    overlay.rect(x+55, y+59, w-55, 1, 0, ui.theme.stroke)
end

function People.draw(ui, view, hud)
    local inbox = view.inbox
    local w, top = math.min(ui.w-30, 574), 97
    local x = (ui.w - w)/2
    if hud.app == "contacts" then
        top = personal(ui, view, x, top, w)
        ui:text("Gespeichert", x+3, top, 16, ui.theme.soft, w, nil, "bold")
        top = top + 12
    end
    local messages = hud.app == "messages"
    local items = messages and conversations(inbox) or Phonebook.sorted(inbox)
    local n = math.floor((ui.h - 31 - top)/60)
    hud.scroll = math.max(0, math.min(hud.scroll, #items - n))
    for i = 1, n do
        local contact = items[hud.scroll+i]
        if contact then row(ui, contact, messages, x, top + (i-1)*60, w) end
    end
    if #items == 0 then
        local title = messages and "Noch keine Nachrichten" or "Noch keine Kontakte"
        local note = messages and "Schreib einem deiner Kontakte." or "Tauscht vor Ort eure Nummern."
        ui:text(title, ui.w/2, top+43, 19, ui.theme.ink, w, "center", "bold")
        ui:text(note, ui.w/2, top+71, 16, ui.theme.soft, w, "center")
        if messages then ui:button("contacts", "Zu den Kontakten", x, top+105, w, 42) end
    elseif #items > n then
        ui:text(("%d - %d / %d"):format(hud.scroll+1, hud.scroll+n, #items), ui.w/2, ui.h-28, 14, ui.theme.soft, w, "center")
    end
end

return People
