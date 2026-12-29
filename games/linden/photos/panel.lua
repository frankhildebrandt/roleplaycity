local Icons = require("games.linden.devices.icons")
local Panel = {ink = 0x192f3b, soft = 0x536874, accent = 0x983556, pale = 0xf3e3e8, grey = 0xe2eae9}

function Panel.width(ui, limit)
    local w = math.min(ui.w-30, limit or 740)
    return (ui.w-w)/2, w
end

function Panel.tabs(ui, photos)
    local x, w = Panel.width(ui, 488)
    local selected = photos.mode
    if selected == "gallery" then selected = "album" end
    if selected ~= "album" and selected ~= "camera" then selected = "feed" end
    overlay.rect(x, 94, w, 37, 12, Panel.grey)
    for i, key in ipairs({"feed", "camera", "album"}) do
        local left = x + w*(i-1)/3
        local label = ({"Feed", "Kamera", "Album"})[i]
        local hover = ui:area("@" .. key, left, 94, w/3, 37)
        if key == selected then overlay.rect(left+2, 96, w/3-4, 33, 10, Panel.accent) end
        local color = key == selected and 0xffffff or hover and Panel.accent or Panel.ink
        ui:text(label, left+w/6, 112, 17, color, w/3-10, "center", "bold")
    end
end

-- Stack the controls under the photograph on a phone and beside it on a tablet.
function Panel.media(ui, top, reserve)
    local x, w = Panel.width(ui, 820)
    local height = ui.h - 32 - top
    if ui.phone then
        local side = math.min(w, height - reserve)
        local y = top + (height - reserve - side)/2
        return {x = (ui.w-side)/2, y = y, side = side, left = x, width = w, top = y+side, bottom = ui.h-32}
    end
    local side = math.min(height, w*0.54)
    return {x = x, y = top+(height-side)/2, side = side, left = x+side+24, width = w-side-24,
        top = top+(height-side)/2, bottom = top+(height+side)/2}
end

function Panel.image(item, x, y, side)
    item.image = item.image or overlay.Photo.new(item.pixels)
    item.image:draw(x, y, side)
end

function Panel.empty(ui, title, note, action, label)
    local x, w = Panel.width(ui, 420)
    local y = (ui.h+70)/2
    overlay.circle(ui.w/2, y-44, 30, Panel.pale)
    Icons.draw("photos", ui.w/2, y-44, 38, Panel.accent)
    ui:text(title, ui.w/2, y+14, 21, Panel.ink, w, "center", "bold")
    ui:text(note, ui.w/2, y+45, 16, Panel.soft, w, "center")
    if action then ui:button("@" .. action, label, x, y+76, w, 40, Panel.accent) end
end

function Panel.arrow(ui, action, x, y, forward)
    local hot = ui:area("@" .. action, x, y, 35, 35)
    overlay.rect(x, y, 35, 35, 10, hot and Panel.pale or Panel.grey)
    local from, to = x + (forward and 14 or 21), x + (forward and 21 or 14)
    overlay.line(from, y+10, to, y+17.5, 2.6, Panel.ink)
    overlay.line(to, y+17.5, from, y+25, 2.6, Panel.ink)
end

function Panel.pager(ui, index, count, x, y, w)
    if index > 1 then Panel.arrow(ui, "prev", x, y, false) end
    if index < count then Panel.arrow(ui, "next", x+w-35, y, true) end
    ui:text(index .. " / " .. count, x+w/2, y+17, 15, Panel.soft, w-75, "center", "bold")
end

function Panel.notice(ui, photos)
    if not photos.message or clock.now() > photos.untilTime then return end
    local x, w = 55, ui.w-110
    overlay.rect(x, 38, w, 39, 12, Panel.ink)
    ui:text(photos.message, ui.w/2, 57, 16, 0xffffff, w-14, "center", "bold")
    ui:area("@dismiss", x, 38, w, 39)
end

return Panel
