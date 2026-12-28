local Layout = require("games.linden.editor.layout")
local UI = require("games.linden.ui.panel")
local Panel = {}
local rect, label = Layout.rect, UI.label
local paper, soft, mint = 0xfff9ee, 0xb2c5c6, 0x8ce3c2
local track, border = 0x243b42, 0x365057

local function filters(l, y, height, gap, count, columns)
    local areas, width = {}, (l.size + gap) / columns
    for i = 0, count do
        local top = y + math.floor(i / columns) * (height + gap)
        areas[i + 1] = rect(l.x + i % columns * width, top, width - gap, height)
    end
    return areas
end

-- Only visible cuts need hit boxes. Reframe the selection after filtering or resizing.
function Panel.layout(picker, l)
    local small = l.compact
    local title = small and 43 or math.min(94, l.h * 0.1)
    local caption, height, gap = small and 19 or 27, small and 26 or 38, small and 4 or 7
    l.titleY = title * 0.53
    l.lengths = filters(l, title + caption, height, gap, #picker.catalogue.lengths, 4)
    local styleY = l.lengths[1].y + height + gap
    l.styles = filters(l, styleY + caption, height, gap, #picker.catalogue.styles, 3)
    if picker.length ~= 0 or picker.style ~= 0 then
        l.reset = rect(l.x + l.size / 2, title, l.size / 2, caption)
    end
    local pad, width = small and 5 or 10, small and 46 or 62
    local y = l.styles[#l.styles].y + height + pad
    l.previous = rect(l.x, y, width, height)
    l.next = rect(l.x + l.size - width, y, width, height)
    local top = y + height + pad
    local space = l.footer - top - pad
    local capacity = math.max(1, math.floor(space / (small and 30 or 42)))
    picker:resize(capacity)
    local rowH = space / capacity
    for i = 1, math.min(capacity, #picker.ids - picker.first + 1) do
        l.rows[i] = rect(l.x, top + (i - 1) * rowH, l.size, rowH - gap)
    end
    return l
end

-- A row without a key only shows its text.
function Panel.shortcut(font, text, keyName, x, cy, size, color, right)
    local span, cap = font:width(text, size, 0), size + 6
    if right then x = x - span - (keyName and cap + 6 or 0) end
    label(font, text, x, cy, size, color, span)
    if not keyName then return end
    x = x + span + 6
    overlay.rect(x, cy - size / 2 - 1, cap, size + 2, 4, border)
    label(font, keyName, x + cap / 2, cy, size - 1, paper, cap - 2, "center")
end

local function filter(font, title, keyName, areas, names, value, size)
    local first = areas[1]
    Panel.shortcut(font, title, keyName, first.x, first.y - size * 0.76, size, paper)
    for i, area in ipairs(areas) do
        local selected, hot = i - 1 == value, UI.hit(area, input.position())
        local color = selected and 0x365957 or hot and border or track
        overlay.rect(area.x, area.y, area.w, area.h, 7, color)
        if selected then overlay.rect(area.cx - 10, area.y + area.h - 3, 20, 2, 1, mint) end
        label(font, names[i - 1] or "Alle", area.cx, area.cy, size, selected and mint or soft, area.w - 8, "center")
    end
end

local function arrow(area, by, enabled)
    local color = enabled and UI.hit(area, input.position()) and border or track
    overlay.rect(area.x, area.y, area.w, area.h, 7, color)
    for _, dy in ipairs({-5, 5}) do
        overlay.line(area.cx - by * 3, area.cy + dy, area.cx + by * 2, area.cy, 2, enabled and mint or 0x647880)
    end
end

local function range(picker, l, fonts, size)
    local count, first = #picker.ids, picker.first
    local last = first + #l.rows - 1
    local text = count .. " Treffer"
    if count > picker.capacity then
        arrow(l.previous, -1, first > 1)
        arrow(l.next, 1, last < count)
        text = ("%d bis %d von %d"):format(first, last, count)
    end
    label(fonts.body, text, l.x + l.size / 2, l.previous.cy, size, soft, l.size - 2 * l.previous.w, "center")
end

function Panel.draw(picker, l, fonts)
    local size, title = l.compact and 14 or 17, l.compact and 24 or 35
    local catalogue = picker.catalogue
    label(fonts.serif, catalogue.title, l.x, l.titleY, title, paper, l.size * 0.41)
    label(fonts.bold, catalogue.labels[picker:chosen()], l.x + l.size, l.titleY, size, mint, l.size * 0.56, "right")
    filter(fonts.bold, "Länge", "Q", l.lengths, catalogue.lengths, picker.length, size - 1)
    filter(fonts.bold, "Stil", "E", l.styles, catalogue.styles, picker.style, size - 1)
    if l.reset then
        local color = UI.hit(l.reset, input.position()) and paper or mint
        Panel.shortcut(fonts.body, "Filter löschen", "R", l.x + l.size, l.reset.cy, size - 1, color, true)
    end
    range(picker, l, fonts, size)
    for i, area in ipairs(l.rows) do
        local index = picker.first + i - 1
        local cut, selected = catalogue.cuts[picker.ids[index]], index == picker.index
        local traits = catalogue.lengths[cut[2]] .. " · " .. catalogue.styles[cut[3]]
        local width = math.min(area.w * 0.4, fonts.body:width(traits, size - 1, 0))
        UI.row(area, selected)
        label(fonts.bold, cut[1], area.x + 12, area.cy, size, selected and mint or paper, area.w - width - 32)
        label(fonts.body, traits, area.x + area.w - 12, area.cy, size - 1, soft, width, "right")
    end
    overlay.rect(l.x, l.footer, l.size, 1, 0, border)
    UI.button(fonts.bold, l.cancel, "Abbrechen", false, l.compact)
    UI.button(fonts.bold, l.save, "Übernehmen", true, l.compact)
end

return Panel
