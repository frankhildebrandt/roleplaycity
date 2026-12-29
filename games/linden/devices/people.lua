local nearby = require("games.linden.social.nearby")
local Text = require("games.linden.social.text")
local Icons = require("games.linden.devices.icons")
local People = {}
local ink, soft, teal, stroke = 0x112f39, 0x526975, 0x116c61, 0xd3dfdd
local colors = {0x24776a, 0xb95b3a, 0x6e5f87, 0x226089, 0x73524b}

function People.face(ui, person, x, y, radius)
    if person.group then
        overlay.circle(x, y, radius, person.inviter and 0x806194 or 0x276e93)
        return Icons.draw("groups", x, y, radius*1.35, 0xffffff)
    end
    local color = colors[tonumber(person.number or "0") % #colors + 1]
    overlay.circle(x, y, radius, color)
    ui:text(Text.initial(person.name), x, y, radius * 1.14, 0xffffff, radius * 1.3, "center", "bold")
end

local function candidates(view)
    local list, known = {}, {}
    for _, contact in ipairs(view.inbox.order) do
        if contact.slot then known[contact.slot] = true end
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
    overlay.rect(x, top, w, 114, 16, 0xdfeee8)
    if ask then
        ui:text(ask.name, x+14, top+22, 21, ink, w-28, nil, "bold")
        ui:text("Möchte Nummern tauschen", x+14, top+46, 16, soft, w-28)
        local half = (w-34)/2
        ui:button("decline " .. ask.number, "Ablehnen", x+12, top+65, half, 37, 0xc3dcd3, ink)
        ui:button("agree " .. ask.number, "Annehmen", x+w-half-12, top+65, half, 37)
    else
        local me = {name = inbox.ownerName or (inbox.number and view.me.name) or "Telefon", number = inbox.number}
        People.face(ui, me, x+37, top+32, 21)
        ui:text(me.name, x+70, top+22, 19, ink, w-85, nil, "bold")
        ui:text("Meine Nummer   " .. (me.number or "-"), x+70, top+43, 16, soft, w-85)
        if not me.number then
            ui:text("Speicher nicht verfügbar", ui.w/2, top+80, 17, soft, w-28, "center")
        elseif inbox.offered then
            ui:button("cancel", "Anfrage zurückziehen", x+12, top+65, w-24, 37, 0xc3dcd3, ink)
        else
            ui:button("near", "Nummer anbieten", x+12, top+65, w-24, 37)
        end
    end
    return top + 134
end

local function summary(contact, messages)
    if contact.inviter then return "Einladung von " .. contact.inviter end
    if not contact.slot and not contact.saved then return contact.number .. "  ·  Nicht erreichbar" end
    local last = messages and contact.history[#contact.history]
    if not last then
        if contact.group then return contact.memberLabel end
        return contact.number .. (contact.slot and "" or "  ·  Offline")
    end
    if last.author then return last.author .. " · " .. last.text end
    return last.text or last.status or "Standort"
end

local function row(ui, item, messages, x, y, w)
    local id = item.direction and "offer " .. item.slot or "thread " .. item.number
    if item.inviter then id = "invitation " .. item.number end
    if ui:area(id, x, y, w, 60) then overlay.rect(x, y, w, 60, 12, 0xe7eeeb) end
    if item.direction then
        Icons.draw("contacts", x+25, y+28, 29, teal)
        ui:text(item.direction, x+55, y+21, 18, ink, w-110, nil, "bold")
        ui:text(("%.1f m"):format(item.distance):gsub("%.", ","), x+55, y+41, 16, soft)
        ui:text("Tauschen", x+w-7, y+30, 16, teal, 72, "right", "bold")
    else
        People.face(ui, item, x+26, y+29, 21)
        ui:text(item.name, x+57, y+19, 19, ink, w-93, nil, "bold")
        local note = summary(item, messages)
        if ui.fonts.body:width(note, 16, 0) > w-94 then
            note = Text.wrap(note, ui.fonts.body, 16, w-110)[1] .. "..."
        end
        ui:text(note, x+57, y+40, 16, soft, w-90)
        Icons.badge(ui, item.unread, x+w-16, y+27)
    end
    overlay.rect(x+55, y+59, w-55, 1, 0, stroke)
end

local function tabs(ui, inbox, groups, x, top, w)
    local function tab(key, label, list, selected, left)
        local count = 0
        for _, item in ipairs(list) do count = count + item.unread end
        local width = w/2-3
        local fill, color = selected and teal or 0xdfece8, selected and 0xffffff or teal
        ui:button(key, label, left, top, width, 35, fill, color)
        Icons.badge(ui, count, left+width-17, top+17)
    end
    tab("messages", "SMS", inbox.order, not groups, x)
    tab("groups", "Gruppen", inbox.rooms, groups, x+w/2+3)
    if not groups then return top+44 end
    ui:button("newgroup", "+ Neue Gruppe", x, top+44, w, 38, 0xe7eeec, teal)
    return top+90
end

function People.draw(ui, view, hud)
    local inbox = view.inbox
    local w, top = math.min(ui.w-30, 574), 97
    local x = (ui.w - w)/2
    if hud.app == "contacts" then
        top = personal(ui, view, x, top, w)
        ui:text("Gespeichert", x+3, top, 16, soft, w, nil, "bold")
        if next(inbox.blocked) then
            ui:area("blocked", x+w-108, top-12, 108, 24)
            ui:text("Gesperrte", x+w-4, top, 16, teal, 100, "right", "bold")
        end
        top = top + 12
    end
    local giving, groups = hud.app == "near", hud.app == "groups"
    local messages = groups or hud.app == "messages"
    if messages and inbox.ownerName then top = tabs(ui, inbox, groups, x, top, w) end
    local items = giving and candidates(view) or groups and inbox.rooms or inbox.order
    local n = math.floor((ui.h - 31 - top)/60)
    hud.scroll = math.max(0, math.min(hud.scroll, #items - n))
    for i = 1, n do
        local contact = items[hud.scroll+i]
        if contact then row(ui, contact, messages, x, top + (i-1)*60, w) end
    end
    if #items == 0 then
        local title = giving and "Niemand in Reichweite" or "Noch keine Kontakte"
        local note = giving and "Geh in Sichtweite auf 3 m heran." or "Tauscht vor Ort eure Nummern."
        if groups then title, note = "Noch keine Gruppen", "Erstelle eine Gruppe für deine Kontakte." end
        ui:text(title, ui.w/2, top+43, 19, ink, w, "center", "bold")
        ui:text(note, ui.w/2, top+71, 16, soft, w, "center")
        if hud.app == "messages" then ui:button("contacts", "Zu den Kontakten", x, top+105, w, 42) end
    elseif #items > n then
        ui:text(("%d - %d / %d"):format(hud.scroll+1, hud.scroll+n, #items), ui.w/2, ui.h-28, 14, soft, w, "center")
    end
end

return People
