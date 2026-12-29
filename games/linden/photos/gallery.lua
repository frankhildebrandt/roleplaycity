local Panel = require("games.linden.photos.panel")
local Gallery = {}

function Gallery.camera(ui, state)
    local camera = state.camera
    local box = Panel.media(ui, 142, 113)
    local x, y, size = box.x, box.y, box.side
    if camera.ready then
        camera.preview:draw(x, y, size)
        for i = 1, 2 do
            overlay.rect(x+size*i/3, y, 1, size, 0, 0x50ffffff)
            overlay.rect(x, y+size*i/3, size, 1, 0, 0x50ffffff)
        end
    else
        overlay.rect(x, y, size, size, 8, Panel.ink)
        local text = camera.blocked and "Zu nah an der Wand" or "Kamera wird geöffnet"
        ui:text(text, x+size/2, y+size/2, 17, 0xffffff, size-14, "center")
    end
    local left, w = box.left, box.width
    local cx, cy = left+w/2, (box.top+box.bottom)/2-19
    if not ui.phone then
        ui:text(camera.selfie and "Selfie" or "Hauptkamera", cx, cy-84, 25, Panel.ink, w, "center", "bold")
        ui:text("Die Aufnahme bleibt auf diesem Gerät.", cx, cy-52, 16, Panel.soft, w, "center")
    end
    ui:button("@flip", camera.selfie and "Motiv" or "Selfie", left, cy-17, w*0.32, 36, Panel.grey, Panel.ink)
    local hover = ui:area("@shoot", cx-30, cy-30, 60, 60)
    overlay.circle(cx, cy, 29, Panel.accent)
    overlay.circle(cx, cy, 25, 0xffffff)
    overlay.circle(cx, cy, 21, hover and 0xc45172 or Panel.accent)
    local level = tostring(camera:zoom()):gsub("%.", ",")
    ui:button("@zoom", level .. "x", left+w*0.68, cy-17, w*0.32, 36, Panel.grey, Panel.ink)
    ui:text("Pfeile oder rechte Maus zum Zielen", cx, cy+46, 15, Panel.soft, w, "center")
    ui:text("Eingabe · Foto privat speichern", cx, cy+66, 15, Panel.ink, w, "center", "bold")
end

function Gallery.album(ui, state)
    local items, i = state.album.items, state.index
    local item = items[i]
    if not item then return Gallery.gallery(ui, state) end
    local box = Panel.media(ui, 142, 128)
    Panel.image(item, box.x, box.y, box.side)
    local x, w, y = box.left, box.width, (box.top+box.bottom)/2 - 60
    ui:button("@gallery", "Übersicht", x, y, w*0.45, 35, Panel.grey, Panel.ink)
    Panel.pager(ui, i, #items, x+w*0.5, y, w*0.5)
    local taken = os.date("!%d.%m.%Y  ·  %H:%M", item.stamp)
    ui:text(taken .. "  ·  Privat", x+w/2, y+56, 16, Panel.soft, w, "center")
    ui:button("@delete", "Löschen", x, y+80, w*0.34, 39, Panel.pale, Panel.accent)
    ui:button("@share", "Beitrag erstellen", x+w*0.36, y+80, w*0.64, 39, Panel.accent)
end

function Gallery.gallery(ui, state)
    local album = state.album
    if #album.items == 0 then
        return Panel.empty(ui, "Dein Album ist leer", "Fotos bleiben zuerst auf diesem Gerät.", "camera", "Kamera öffnen")
    end
    local x, w = Panel.width(ui, 652)
    local columns = ui.phone and 3 or 5
    local step = (w+6)/columns
    local rows = math.max(1, math.floor((ui.h-236)/step))
    local size, capacity = step-6, columns*rows
    local pages = math.ceil(#album.items / capacity)
    state.page = math.max(1, math.min(pages, state.page or 1))
    ui:text("Privat · Nur auf diesem Gerät", x, 155, 16, Panel.ink, w-65, nil, "bold")
    ui:text(#album.items .. " / " .. album.limit, x+w, 155, 15, Panel.soft, 63, "right")
    for i = 0, capacity-1 do
        local n = (state.page-1)*capacity+i+1
        local item = album.items[n]
        if not item then break end
        local left, top = x+(i%columns)*step, 177+math.floor(i/columns)*step
        Panel.image(item, left, top, size)
        if ui:area("@photo " .. n, left, top, size, size) then overlay.rect(left, top, size, size, 0, 0x2fffffff) end
    end
    if pages > 1 then Panel.pager(ui, state.page, pages, x, ui.h-69, w) end
end

return Gallery
