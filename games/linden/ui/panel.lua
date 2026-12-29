local Panel = {}
local ink, line, mint = 0x11232a, 0x344c53, 0x91e2c6
local paper, soft = 0xfff9ee, 0xaac0c2

local function rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

function Panel.hit(r, x, y)
    return x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h
end

function Panel.label(font, text, x, cy, size, color, width, align)
    local pixels = font:width(text, size, 0)
    if pixels > width then
        size = size * width / pixels
        pixels = font:width(text, size, 0)
    end
    if align == "center" then x = x - pixels/2 elseif align == "right" then x = x - pixels end
    font:draw(text, math.floor(x + 0.5), math.floor(cy - size / 2), size, color, 0)
end

-- Keep all interactive positions in logical window coordinates, also on Retina screens.
function Panel.layout(count, rows, zoom)
    local w, h = window.size()
    local side = math.min(w * 0.64, math.max(326, math.min(540, w * 0.42)))
    local small = side < 410 or h < 610
    local pad = small and 14 or 28
    local x, size = w - side + pad, side - 2*pad
    local top, tab = small and 55 or 94, small and 31 or 43
    local perLine = count <= 7 and size >= 69 * count and count or 5
    local lines = math.max(1, math.ceil(count / perLine))
    local columns = math.ceil(count / lines)
    local footer = h - (small and 78 or 121)
    if small then tab = math.max(22, math.min(tab, math.floor((footer - top - 8 - 6 * 26) / lines))) end
    local first = top + lines * tab + (small and 8 or 18)
    local gap = small and 4 or 8
    local height = math.min((footer - first) / rows, small and 58 or 78)
    local dense = small or height - gap < 44
    local btn = small and 34 or 47
    local buttons = h - pad - btn
    local layout = {
        w = w, h = h, stage = w - side, side = side, x = x, size = size, pad = pad, small = small, dense = dense,
        titleY = top * 0.53, tabs = {}, rows = {}, angles = {}, note = buttons - (small and 15 or 24),
        zoom = rect(0, h - 10, 0, 0),
        back = rect(x, buttons, size * 0.44, btn),
        next = rect(x + size * 0.44 + 9, buttons, size * 0.56 - 9, btn),
    }
    if zoom then
        local width = math.min(layout.stage - 24, small and 174 or 205)
        layout.zoom = rect((layout.stage - width) / 2, buttons, width, btn)
    end
    for i = 1, count do
        local line = math.floor((i - 1) / columns)
        local width = size / math.min(columns, count - line * columns)
        layout.tabs[i] = rect(x + (i - 1) % columns * width, top + line * tab, width, tab)
    end
    for i = 1, rows do layout.rows[i] = rect(x, first + (i-1)*height, size, height - gap) end
    return layout
end

function Panel.button(font, r, value, primary, small)
    local hot = Panel.hit(r, input.position())
    overlay.rect(r.x, r.y, r.w, r.h, 9, primary and (hot and 0xb7f3dc or mint) or (hot and line or 0x253d44))
    Panel.label(font, value, r.cx, r.cy, small and 14 or 17, primary and ink or paper, r.w - 14, "center")
end

function Panel.draw(layout, fonts, title, caption, names, page)
    local l, small = layout, layout.small
    overlay.rect(l.stage, 0, l.side, l.h, 0, 0xf210222a)
    overlay.rect(l.stage, 0, 1, l.h, 0, 0x52667a79)
    Panel.label(fonts.serif, title, l.x, l.titleY, small and 23 or 32, paper, l.size * 0.68)
    Panel.label(fonts.bold, caption, l.x+l.size, l.titleY, small and 13 or 15, mint, l.size * 0.31, "right")
    for i, area in ipairs(l.tabs) do
        local selected, hot = area.selected or not area.target and i == page, Panel.hit(area, input.position())
        if hot then overlay.rect(area.x, area.y, area.w, area.h, 5, 0x233d44) end
        local color = selected and mint or hot and paper or soft
        Panel.label(fonts.bold, area.label or names[i], area.cx, area.cy-1, small and 14 or 16, color, area.w-8, "center")
        overlay.rect(area.x, area.y+area.h-2, area.w, 2, 0, selected and mint or line)
    end
end

function Panel.row(area, selected)
    local hot = Panel.hit(area, input.position())
    overlay.rect(area.x, area.y, area.w, area.h, 8, hot and 0x304c52 or selected and 0x29434b or 0x1b323a)
    if selected then overlay.rect(area.x, area.y + 7, 3, area.h - 14, 2, mint) end
    return hot
end

return Panel
