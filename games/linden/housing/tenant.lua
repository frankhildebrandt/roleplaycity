local Furniture = require("games.linden.housing.furniture")
local Homes = require("games.linden.housing.homes")
local plan = require("games.linden.housing.plan")
local Tenant = {}
local ink, soft, pale = 0x112f39, 0x526975, 0xe2ece9

local function contacts(inbox)
    local list = {}
    for _, contact in ipairs(inbox.order) do
        if contact.slot then list[#list+1] = contact end
    end
    return list
end

local function row(ui, item, bell, x, y, w)
    local tail = bell and 215 or 128
    local id = item.number or "Nr. " .. item.ticket
    overlay.rect(x, y, w, 44, 9, 0xffffff)
    ui:text(item.name, x+12, y+22, 17, ink, w-tail-93, nil, "bold")
    ui:text(id, x+w-tail-7, y+22, 15, soft, 72, "right")
    if bell then
        ui:button("@decline " .. item.ticket, "Ablehnen", x+w-211, y+5, 96, 34, pale, ink)
        ui:button("@admit " .. item.ticket, "Einlassen", x+w-109, y+5, 103, 34)
    elseif item.number then
        ui:button("@ask grant " .. item.number, "Übergeben", x+w-119, y+5, 113, 34)
    else
        ui:button("@ask revoke " .. item.ticket, "Entziehen", x+w-119, y+5, 113, 34, 0xfae7e2, 0x9e3f36)
    end
end

-- Each button addresses one grant or invitation, independent of scrolling and network slot reuse.
function Tenant.people(ui, home, page, inbox, hud, x, y, w, h)
    local bell, online = page.tab == "bell", page.tab == "give"
    local list = bell and home.rings or online and contacts(inbox) or home.keys
    if bell then
        ui:text("Einmaliger Besuch · 45 Sekunden zum Antworten", x, y+17, 16, soft, w)
    else
        ui:button("@tab keys", ("Vergeben (%d/%d)"):format(#home.keys, Homes.keyLimit),
            x, y, w/2-4, 34, online and pale or ink, online and ink or 0xffffff)
        ui:button("@tab give", "Online-Kontakte", x+w/2+4, y, w/2-4, 34,
            online and ink or pale, online and 0xffffff or ink)
    end
    if #list == 0 then
        local title = bell and "Niemand klingelt." or online and "Keine Kontakte online." or "Noch kein Schlüssel vergeben."
        ui:text(title, x+w/2, y+h*.45, 20, ink, w-20, "center", "bold")
        if bell then
            ui:text("Besucher klingeln mit E an deiner Tür.", x+w/2, y+h*.61, 17, soft, w-20, "center")
        elseif online then
            ui:button("@contacts", "Nummern tauschen", x+w/2-102, y+h*.56, 204, 39)
        else
            ui:button("@tab give", "Kontakt wählen", x+w/2-92, y+h*.56, 184, 39)
        end
        return
    end
    local rows = math.floor((h-80)/49)
    hud.scroll = math.max(0, math.min(hud.scroll, #list-rows))
    for i = 1, math.min(rows, #list) do row(ui, list[hud.scroll+i], bell, x, y+44+(i-1)*49, w) end
    if #list > rows then
        ui:button("@prev", "Zurück", x, y+h-32, 94, 32, pale, ink)
        ui:button("@next", "Weiter", x+w-94, y+h-32, 94, 32, pale, ink)
        local label = ("%d - %d von %d"):format(hud.scroll+1, hud.scroll+rows, #list)
        ui:text(label, x+w/2, y+h-16, 16, soft, w-200, "center")
    end
end

-- Show the tenant the same three slot choices on the floor plan and in the room list.
function Tenant.furnish(ui, flat, home, page, x, y, w, h)
    local top, width = h-98, math.floor(w*.43)
    plan(ui, flat, x, y, width, top, page.slot)
    for i, spot in ipairs(flat.slots) do
        local piece, step = Furniture.byId[home.items[i]], top/#flat.slots
        local selected, dx, dy = i == page.slot, x+width+9, y+(i-1)*step
        local hot = ui:area("@slot " .. i, dx, dy, w-width-9, step-5)
        overlay.rect(dx, dy, w-width-9, step-5, 9, selected and flat.color or hot and pale or 0xffffff)
        ui:text(i .. "   " .. spot.name, dx+13, dy+step*.28, 17, selected and 0xffffff or ink, w-width-33, nil, "bold")
        ui:text(piece and piece.name or "Freier Platz", dx+13, dy+step*.66, 15, selected and 0xffffff or soft, w-width-33)
    end
    local step = (w+6)/4
    for i = 0, #Furniture do
        local piece = Furniture[i+1]
        local selected = piece and home.items[page.slot] == piece.id
        local id, name = piece and piece.id or "empty", piece and piece.name or "Entfernen"
        ui:button("@pick " .. id, name, x+i%4*step, y+top+10+math.floor(i/4)*46, step-6, 40,
            selected and flat.color or piece and pale or 0xfae7e2, selected and 0xffffff or piece and ink or 0x9e3f36)
    end
end

return Tenant
