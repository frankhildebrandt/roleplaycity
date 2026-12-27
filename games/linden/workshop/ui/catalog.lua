local S = require("games.linden.workshop.ui.style")
local model = require("games.linden.workshop.ui.models")

local function summary(item)
    if item.draft then return "Platzhalter" end
    local count = tostring(item.triangles):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
    local triangles = count .. (item.triangles == 1 and " Dreieck" or " Dreiecke")
    local boxes = item.colliders == 1 and "1 Box" or item.colliders .. " Boxen"
    return triangles .. "  ·  " .. boxes
end

local function row(fonts, l, area, item, selected, hover)
    local pad, size = l.small and 6 or 9, l.small and 16 or 19
    local icon = math.min(area.h - 6, l.small and 43 or 56)
    local left, top = area.x + pad, area.cy - icon / 2
    local x = left + icon + pad
    local width = area.x + area.w - x - pad
    S.box(area, selected and S.current or (hover and S.border or S.track))
    if selected then overlay.rect(area.x, area.y + 6, 3, area.h - 12, 1.5, S.mint) end
    overlay.rect(left, top, icon, icon, 7, 0x172f38)
    model(item.id, left, top, icon)
    S.text(fonts.bold, item.name, x, area.cy - size * 0.51, size, selected and S.mint or S.paper, width)
    S.text(fonts.body, summary(item), x, area.cy + size * 0.55, size - 2, item.draft and S.gold or S.soft, width)
end

local function arrow(area, dir, enabled, hover)
    S.box(area, hover and enabled and S.border or S.track, 6)
    local x, y = area.cx, area.cy
    local color = enabled and S.mint or 0x688082
    overlay.line(x - 6, y - 3 * dir, x, y + 3 * dir, 2, color)
    overlay.line(x + 6, y - 3 * dir, x, y + 3 * dir, 2, color)
end

return function(fonts, l, view, hover)
    local reload, count = l.reload, #view.items
    local size, gap = l.small and 15 or 18, l.small and 7 or 10
    local key = l.small and 27 or 32
    S.text(fonts.bold, "Modelle  " .. count, l.x, reload.cy, size, S.paper, reload.x - l.x - gap)
    S.box(reload, hover == "reload" and S.border or S.track)
    S.key(fonts.bold, "F5", reload.x + gap, reload.cy, key, size - 2)
    S.text(fonts.bold, "Neu laden", reload.x + key + gap * 2, reload.cy, size - 1, S.paper, reload.w - key - gap * 3)
    if count == 0 then
        S.center(fonts.body, "Keine Modelle geladen", l.x + l.width / 2, l.first + 22, size, S.soft)
    end
    for _, area in ipairs(l.rows) do
        row(fonts, l, area, view.items[area.index], area.index == view.index, hover == area.action)
    end
    if l.scrollUp then
        local first, last = l.rows[1].index, l.rows[#l.rows].index
        arrow(l.scrollUp, -1, first > 1, hover == "scrollUp")
        arrow(l.scrollDown, 1, last < count, hover == "scrollDown")
        local range = ("%d - %d  /  %d"):format(first, last, count)
        S.center(fonts.body, range, l.x + l.width / 2, l.scrollUp.cy, size - 1, S.soft, l.width - 2 * l.scrollUp.w)
    end
end
