local Text = require("games.linden.social.text")
local Rules = require("games.linden.social.phone.rules")
local Thread = require("games.linden.devices.thread")
local Groups = {}
local ink, soft, teal, pale = 0x112f39, 0x526975, 0x116c61, 0xdfeee8

local function bounds(ui)
    local w = math.min(ui.w-32, 510)
    return (ui.w-w)/2, w
end

local function create(view, hud)
    local inbox = view.inbox
    local name = Text.trim(inbox.groupDraft or "")
    if not inbox.creating and Rules.name(name) then
        inbox.creating = true
        hud:send("group " .. name)
    end
end

function Groups.input(view, hud)
    local inbox = view.inbox
    if inbox.creating then return end
    inbox.groupDraft = Thread.input(inbox.groupDraft or "", Rules.title)
    if input.pressed(key.enter) then create(view, hud) end
end

function Groups.press(action, view, hud)
    if action == "create" then create(view, hud) end
end

function Groups.new(ui, view, hud, time)
    local x, w = bounds(ui)
    local name = view.inbox.groupDraft or ""
    ui:text("Gruppenname", x+4, 124, 17, soft, w, nil, "bold")
    ui:text(Text.length(name) .. " / " .. Rules.title, x+w-4, 124, 15, soft, 70, "right")
    overlay.rect(x, 146, w, 53, 14, 0xe7eeec)
    if name == "" then ui:text("Namen eingeben", x+17, 172, 18, soft, w-34) end
    ui:text(name, x+14, 172, 19, ink, w-31)
    if time % 1 < 0.6 then
        local width = math.min(w-31, ui.fonts.body:width(name, 19, 0))
        overlay.rect(x+15+width, 162, 2, 20, 0, teal)
    end
    ui:text("Danach lädst du Kontakte ein.", x+4, 223, 16, soft, w-8)
    ui:text("Jede Person entscheidet selbst.", x+4, 245, 16, soft, w-8)
    ui:button("@create", "Gruppe erstellen", x, 279, w, 42, Rules.name(Text.trim(name)) and teal or soft)
end

function Groups.invitation(ui, view, hud)
    local x, w = bounds(ui)
    local room = view.inbox.groups[hud.number]
    ui:text(room.name, ui.w/2, 143, 23, ink, w, "center", "bold")
    ui:text(room.inviter .. " lädt dich ein.", ui.w/2, 180, 17, teal, w, "center", "bold")
    ui:text("Mitglieder sehen deinen Namen.", ui.w/2, 226, 16, soft, w, "center")
    ui:text("Du liest ab deinem Beitritt mit.", ui.w/2, 248, 16, soft, w, "center")
    ui:button("accept " .. room.number, "Annehmen", x, 289, w, 42)
    ui:button("decline " .. room.number, "Ablehnen", x, 342, w, 42, pale, ink)
end

-- Page through real members or the viewer's own contacts. Invitations never grant membership.
function Groups.members(ui, view, hud)
    local room = view.inbox.groups[hud.number]
    local x, w = bounds(ui)
    local picking = hud.app == "invitees"
    local items = picking and view.inbox.order or room.members
    local top, step = picking and 164 or 214, picking and 60 or 44
    local rows = math.floor((ui.h - top - (picking and 54 or 111)) / step)
    hud.scroll = math.max(0, math.min(hud.scroll, #items-rows))
    ui:text(room.name, x+3, 115, 21, ink, w-6, nil, "bold")
    ui:text(room.memberLabel .. "  ·  bis zu " .. Rules.members .. " Personen", x+3, 140, 16, soft, w-6)
    if not picking then
        ui:button("invitees", "Kontakte einladen", x, 162, w, 40)
        ui:button("leavegroup", "Gruppe verlassen", x, ui.h-81, w, 39, 0xf3e3df, 0x923e34)
    end
    for i = 1, rows do
        local index, y = hud.scroll+i, top+(i-1)*step
        local item = items[index]
        if not item then break end
        if picking then
            local pending = room.outgoing[item.number]
            local verb = pending and "revoke" or "invite"
            ui:text(item.name, x+4, y+18, 18, ink, w-130, nil, "bold")
            ui:text(item.number .. (item.slot and "" or "  ·  Offline"), x+4, y+40, 15, soft, w-130)
            if room.known[item.number] then
                ui:text("Mitglied", x+w-58, y+28, 16, soft, 116, "center", "bold")
            else
                ui:button(verb .. " " .. room.number .. " " .. item.number, pending and "Zurückziehen" or "Einladen",
                    x+w-116, y+10, 116, 37, pending and pale or teal, pending and ink or 0xffffff)
            end
        else
            ui:text(item, x+5, y+21, 18, ink, w-50)
            if index == 1 then ui:text("Du", x+w-5, y+21, 16, teal, 40, "right", "bold") end
        end
        overlay.rect(x+3, y+step-1, w-6, 1, 0, 0xd3dfdd)
    end
    if #items == 0 then
        ui:text("Noch keine Kontakte", ui.w/2, top+45, 18, soft, w, "center")
        ui:button("contacts", "Nummern tauschen", x, top+81, w, 41)
    elseif #items > rows then
        local note = ("%d - %d / %d"):format(hud.scroll+1, hud.scroll+rows, #items)
        ui:text(note, ui.w/2, top+rows*step+13, 14, soft, w, "center")
    end
end

return Groups
