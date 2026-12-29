local Privacy = {}
local ink, soft, teal = 0x112f39, 0x526975, 0x116c61

-- Explain the effects before deleting a direct conversation or giving up group access.
function Privacy.confirm(ui, view, hud)
    local chat = view.inbox:thread(hud.number)
    local w = math.min(ui.w-34, 458)
    local x = (ui.w-w)/2
    local title, action = "Kontakt sperren", "block "
    local lines = {"Beide verlieren den SMS-Verlauf.", "Neue Angebote sind gesperrt.",
        "Gemeinsame Gruppen bleiben sichtbar."}
    if chat.group then
        title, action = "Gruppe verlassen", "leave "
        lines = {"Du verlierst den Zugriff auf den Chat.", "Deine Einladungen verfallen.",
            "Für den Wiedereintritt brauchst du", "eine neue Einladung."}
    end
    ui:text(chat.name, ui.w/2, 128, 22, ink, w, "center", "bold")
    if not chat.group then ui:text(chat.number, ui.w/2, 155, 16, teal, w, "center") end
    for i, line in ipairs(lines) do ui:text(line, ui.w/2, 172+i*24, 16, soft, w, "center") end
    ui:button(action .. hud.number, title, x, 305, w, 42, 0xa53f35)
    ui:button("back", "Abbrechen", x, 357, w, 42, 0xdfeee8, ink)
end

function Privacy.blocked(ui, view, hud)
    local w = math.min(ui.w-32, 510)
    local x, items = (ui.w-w)/2, {}
    for number in pairs(view.inbox.blocked) do items[#items+1] = number end
    table.sort(items)
    local rows = math.floor((ui.h-205)/60)
    hud.scroll = math.max(0, math.min(hud.scroll, #items-rows))
    ui:text("Nach der Freigabe könnt ihr vor Ort", x+4, 115, 16, soft, w-8)
    ui:text("erneut Nummern tauschen.", x+4, 136, 16, soft, w-8)
    for i = 1, rows do
        local number, y = items[hud.scroll+i], 156+(i-1)*60
        if not number then break end
        ui:text(view.inbox.blocked[number], x+4, y+18, 18, ink, w-131, nil, "bold")
        ui:text(number, x+4, y+40, 15, soft, w-131)
        ui:button("unblock " .. number, "Freigeben", x+w-116, y+10, 116, 37)
    end
    if #items == 0 then ui:text("Keine Sperren", ui.w/2, 226, 19, ink, w, "center") end
    if #items > rows then
        local note = ("%d - %d / %d"):format(hud.scroll+1, hud.scroll+rows, #items)
        ui:text(note, ui.w/2, ui.h-32, 14, soft, w, "center")
    end
end

return Privacy
