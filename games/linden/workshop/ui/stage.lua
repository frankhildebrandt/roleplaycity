local S = require("games.linden.workshop.ui.style")

local function navigation(font, l, view, hover)
    local size, gap = l.small and 16 or 19, l.small and 8 or 11
    local function tool(r) S.box(r, hover == r.action and S.border or S.panel, 10) end
    local area, help = l.map, l.help
    local px, y = area.x + gap + 10, area.cy
    local key = area.x + area.w - (l.small and 92 or 112)
    tool(area)
    overlay.arc(px, y - 2, 7.5, 2, 135, 405, S.mint)
    overlay.line(px - 5, y + 2, px, y + 9, 2, S.mint)
    overlay.line(px + 5, y + 2, px, y + 9, 2, S.mint)
    overlay.circle(px, y - 2, 2, S.mint)
    S.text(font, view.location, px + 15, y, size, S.paper, key - px - 2 * gap - 15)
    overlay.rect(key - gap, area.y + 8, 1, area.h - 16, 0, S.border)
    S.key(font, "Tab", key, y, size + 18, size - 2)
    S.text(font, "Karte", key + size + 24, y, size - 1, S.paper)
    tool(help)
    S.key(font, "H", help.x + gap, y, size + 7, size - 2)
    S.text(font, "Hilfe", help.x + gap * 2 + size + 7, y, size - 1, S.paper)
    for i, button in ipairs({l.undo, l.redo}) do
        tool(button)
        S.turn(button.x + gap + 8, y, i == 1 and -1 or 1)
        S.key(font, i == 1 and "Z" or "Y", button.cx + 1, y, size + 7, size - 2)
    end
end

local function instruction(view, hover, small)
    local guide = small and "WASD bewegen  ·  Rechts ziehen" or
        "WASD bewegen  ·  Rechts ziehen  ·  Mausrad zoomt"
    if view.mode == "select" then
        if view.selected then
            return "Objekt " .. view.selected .. " auswählen", "Klick zum Verschieben  ·  Entf löscht", S.gold
        end
        return "Objekt auswählen", guide, S.mint
    end
    local moving = view.mode == "move"
    if moving then guide = "Esc bricht ab  ·  Entf löscht" end
    if not view.valid and not hover then
        if view.reason and view.reason ~= view.message then
            return view.reason, "Andere Position wählen", S.warning
        end
        return "Position wählen", guide, S.soft
    end
    if moving then return "Klick bestätigt die Position", guide, S.gold end
    return "Klick zum Platzieren", guide, S.mint
end

local function info(fonts, l, view, hover)
    local area = l.info
    local size, gap = l.small and 15 or 18, l.small and 12 or 17
    local x, width = area.x + gap, area.w - 2 * gap
    local first, second = area.cy - size * 0.68, area.cy + size * 0.68
    local title, hint, color = instruction(view, hover, l.small)
    S.box(area, S.panel, 10)
    overlay.circle(x + 4, first, 4, color)
    local split = color == S.warning and 0.63 or 0.46
    S.text(fonts.bold, title, x + 17, first, size, S.paper, width * split - 25)
    S.text(fonts.body, hint, x + width, first, size - 1, S.soft, width * (1 - split), 1)
    local values = {view.x, view.y, view.z, view.distance}
    for i, axis in ipairs({"X", "Y", "Z", "Abstand"}) do
        local value = values[i]
        local number = (i == 4 and "%.1f m" or "%.2f m"):format(value):gsub("%.", ",")
        local label = axis .. "  " .. number
        S.text(fonts.body, label, x + (i - 1) * width * 0.242, second, size - 1, S.soft, width * 0.24)
    end
end

local function notice(fonts, l, view)
    local area, size = l.notice, l.small and 15 or 18
    local color = view.error and S.warning or S.mint
    S.box(area, view.error and 0xf547302f or 0xf51a3c39, 10)
    overlay.rect(area.x + 9, area.y + 9, 3, area.h - 18, 1.5, color)
    local text = view.message:gsub("%s+", " ")
    local x, width = area.x + 23, area.w - 34
    if fonts.bold:width(text, size, 0) <= width then
        S.text(fonts.bold, text, x, area.cy, size, color)
        return
    end
    local split = 0
    for i in text:gmatch("() ") do
        if fonts.bold:width(text:sub(1, i - 1), size, 0) > width then break end
        split = i
    end
    if split == 0 then return S.text(fonts.bold, text, x, area.cy, size, color, width) end
    S.text(fonts.bold, text:sub(1, split - 1), x, area.cy - size * 0.6, size, color, width)
    S.text(fonts.bold, text:sub(split + 1), x, area.cy + size * 0.6, size, color, width)
end

return function(fonts, layout, view, hover)
    navigation(fonts.bold, layout, view, hover)
    info(fonts, layout, view, hover)
    if layout.notice then notice(fonts, layout, view) end
end
