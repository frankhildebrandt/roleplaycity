local Scroll = require("games.linden.gestures.area.scroll")
local UI = require("games.linden.ui.panel")
local rect = UI.rect
-- Rows each column shows at once. The description below the entries takes the room of two.
local Layout = {rows = 9, entries = 7}
local handle = 8

-- The cells of a column by their place in the list. A longer list leaves room for a bar at the right edge.
local function column(area, count, rows, first, step, height)
    first = Scroll.clamp(first, count, rows)
    local cells, bar = {}, Scroll.bar(area, first, count, rows, handle)
    local width = area.w - (bar and handle + 4 or 0)
    for i = first + 1, math.min(count, first + rows) do
        cells[i] = rect(area.x, area.y + (i - first - 1) * step, width, height)
    end
    return cells, bar
end

-- Groups on the left, their entries on the right with a description below. The page covers exactly the palette it
-- came from, so neither the panel nor the way out moves. "scroll" tells how far each of the two lists has moved.
function Layout.new(palette, page, group, scroll)
    local l = setmetatable({}, {__index = palette})
    local p, pad, gap = palette.panel, palette.pad, palette.gap
    local top, bottom = p.y + palette.header, p.y + p.h - palette.foot
    local step = (bottom - top + gap) / Layout.rows
    local left = math.floor((p.w - 2 * pad) * 0.37)
    local x, w = p.x + pad + left + 2 * gap, p.w - 2 * pad - left - 2 * gap
    local shown = math.min(#page.groups[group], Layout.entries)
    l.columns = {groups = rect(p.x + pad, top, left, bottom - top), items = rect(x, top, w, shown * step - gap)}
    l.bars = {}
    l.groups, l.bars.groups = column(l.columns.groups, #page.groups, Layout.rows, scroll and scroll.groups or 0, step, step - gap)
    l.items, l.bars.items = column(l.columns.items, #page.groups[group], Layout.entries, scroll and scroll.items or 0, step, step - gap)
    l.back = rect(p.x + pad, palette.close.y, palette.close.h, palette.close.h)
    l.card = rect(x, top + shown * step, w, bottom - top - shown * step)
    return l
end

function Layout.find(cells, x, y)
    for i, area in pairs(cells) do
        if UI.hit(area, x, y) then return i end
    end
end

return Layout
