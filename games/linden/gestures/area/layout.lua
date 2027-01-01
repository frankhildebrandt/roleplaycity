local UI = require("games.linden.ui.panel")
local rect = UI.rect
local Layout = {rows = 13}

-- Groups on the left, their entries on the right with a description below. The page covers exactly the palette it
-- came from, so neither the panel nor the way out moves.
function Layout.new(palette, page, group)
    local l = setmetatable({items = {}, groups = {}}, {__index = palette})
    local p, pad, gap = palette.panel, palette.pad, palette.gap
    local entries = page.groups[group]
    assert(#page.groups <= Layout.rows and #entries + 2 <= Layout.rows, "Split the group, its entries do not fit")
    local top, bottom = p.y + palette.header, p.y + p.h - palette.foot
    local height = (bottom - top + gap) / Layout.rows - gap
    local function row(i) return top + (i - 1) * (height + gap) end
    local left = math.floor((p.w - 2 * pad) * 0.37)
    local x, w = p.x + pad + left + 2 * gap, p.w - 2 * pad - left - 2 * gap
    l.back = rect(p.x + pad, palette.close.y, palette.close.h, palette.close.h)
    for i = 1, #page.groups do l.groups[i] = rect(p.x + pad, row(i), left, height) end
    for i = 1, #entries do l.items[i] = rect(x, row(i), w, height) end
    l.card = rect(x, row(#entries + 1), w, bottom - row(#entries + 1))
    return l
end

function Layout.find(list, x, y)
    for i, area in ipairs(list) do
        if UI.hit(area, x, y) then return i end
    end
end

return Layout
