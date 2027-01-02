local nearby = require("games.linden.social.nearby")
local Text = require("games.linden.social.text")
local Phonebook = require("games.linden.social.phonebook")
local Icons = require("games.linden.devices.icons")
local People = {}
local colors = {0x24776a, 0xb95b3a, 0x6e5f87, 0x226089, 0x73524b}

function People.face(ui, person, x, y, radius)
    local color = colors[tonumber(person.number or "0") % #colors + 1]
    overlay.circle(x, y, radius, color)
    local initial = person.name:match("^[^\128-\191]?[\128-\191]*"):upper()
    ui:text(initial, x, y, radius * 1.14, 0xffffff, radius * 1.3, "center", "bold")
end

local function candidates(view)
    local list, known = {}, {}
    for _, contact in pairs(view.inbox.contacts) do
        if contact.slot and not contact.stranger then known[contact.slot] = true end
    end
    local me = view.me
    for id, p in pairs(view.players) do
        if id ~= me.id and not known[id] then
            local d = nearby(view.world, me, p)
            if d then
                local angle = math.atan2(p.x - me.x, me.z - p.z) - view.yaw
                local bearing = math.floor((angle + math.pi/4)/(math.pi/2)) % 4
                local where = ({"Vor dir", "Rechts von dir", "Hinter dir", "Links von dir"})[bearing + 1]
                list[#list + 1] = {slot = id, distance = d, direction = where}
            end
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

local function personal(ui, view, x, top, w)
    local inbox = view.inbox
    local ask = inbox.invite
    overlay.rect(x, top, w, 114, 16, ui.theme.panel)
    if ask then
        ui:text(ask.name, x+14, top+22, 21, ui.theme.ink, w-28, nil, "bold")
        ui:text("Möchte Nummern tauschen", x+14, top+46, 16, ui.theme.soft, w-28)
        local half = (w-34)/2
        ui:button("decline " .. ask.number, "Ablehnen", x+12, top+65, half, 37, ui.theme.quiet, ui.theme.ink)
        ui:button("agree " .. ask.number, "Annehmen", x+w-half-12, top+65, half, 37)
    else
        local me = {name = view.name, number = inbox.number}
        People.face(ui, me, x+37, top+32, 21)
        ui:text(me.name, x+70, top+22, 19, ui.theme.ink, w-85, nil, "bold")
        ui:text("Meine Nummer   " .. (me.number or "-"), x+70, top+43, 16, ui.theme.soft, w-85)
        if inbox.offered then
            ui:button("cancel", "Anfrage zurückziehen", x+12, top+65, w-24, 37, ui.theme.quiet, ui.theme.ink)
        else
            ui:button("near", "Nummer anbieten", x+12, top+65, w-24, 37)
        end
    end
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
    local id = item.direction and "offer " .. item.slot or (messages and "thread " or "contact ") .. item.number
    if ui:area(id, x, y, w, 60) then overlay.rect(x, y, w, 60, 12, ui.theme.hover) end
    if item.direction then
        Icons.draw("contacts", x+25, y+28, 29, ui.theme.accent)
        ui:text(item.direction, x+55, y+21, 18, ui.theme.ink, w-110, nil, "bold")
        ui:text(("%.1f m"):format(item.distance):gsub("%.", ","), x+55, y+41, 16, ui.theme.soft)
        ui:text("Tauschen", x+w-7, y+30, 16, ui.theme.accent, 72, "right", "bold")
    else
        People.face(ui, item, x+26, y+29, 21)
        ui:text(item.name, x+57, y+19, 19, ui.theme.ink, w-93, nil, "bold")
        local note = summary(item, messages)
        if ui.fonts.body:width(note, 16, 0) > w-94 then
            note = Text.wrap(note, ui.fonts.body, 16, w-110)[1] .. "..."
        end
        ui:text(note, x+57, y+40, 16, ui.theme.soft, w-90)
        if messages then Icons.badge(ui, item.unread, x+w-16, y+27)
        else Icons.round(ui, "thread " .. item.number, "messages", x+w-21, y+29, 16, ui.theme.round, ui.theme.accent) end
    end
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
    local giving = hud.app == "near"
    local messages = hud.app == "messages"
    local items = giving and candidates(view) or messages and conversations(inbox) or Phonebook.sorted(inbox)
    local n = math.floor((ui.h - 31 - top)/60)
    hud.scroll = math.max(0, math.min(hud.scroll, #items - n))
    for i = 1, n do
        local contact = items[hud.scroll+i]
        if contact then row(ui, contact, messages, x, top + (i-1)*60, w) end
    end
    if #items == 0 then
        local title = giving and "Niemand in Reichweite" or messages and "Noch keine Nachrichten" or "Noch keine Kontakte"
        local note = giving and "Geh in Sichtweite auf 3 m heran." or messages and "Schreib einem deiner Kontakte."
            or "Tauscht vor Ort eure Nummern."
        ui:text(title, ui.w/2, top+43, 19, ui.theme.ink, w, "center", "bold")
        ui:text(note, ui.w/2, top+71, 16, ui.theme.soft, w, "center")
        if messages then ui:button("contacts", "Zu den Kontakten", x, top+105, w, 42) end
    elseif #items > n then
        ui:text(("%d - %d / %d"):format(hud.scroll+1, hud.scroll+n, #items), ui.w/2, ui.h-28, 14, ui.theme.soft, w, "center")
    end
end

return People
