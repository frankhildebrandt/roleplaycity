local Catalog = require("games.linden.gestures.catalog")
local Dance = require("games.linden.gestures.dance")
local UI = require("games.linden.ui.panel")
local Layout = {columns = 3, count = Catalog.before()}

local function rows(kind)
    return math.ceil(#Catalog[kind] / Layout.columns)
end

local function rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

-- Use logical pixels for both drawing and input. Leave the avatar in view on wide screens.
function Layout.new()
    local w, h = window.size()
    local scale = math.max(0, math.min(1.3, (h - 420) / 360))
    local function size(base, extra) return math.floor(base + scale * extra + 0.5) end
    local pad, gap = size(12, 10), size(3, 4)
    local header, section, footer = size(36, 33), size(23, 22), size(28, 23)
    local heights = {emote = size(38, 35), walk = size(32, 21), seat = size(32, 21)}
    local cell = size(132, 21)
    local width = cell * Layout.columns + (Layout.columns - 1) * gap + 2 * pad
    local tops, height = {}, header
    for _, kind in ipairs(Catalog.kinds) do
        tops[kind] = height
        height = height + rows(kind) * (heights[kind] + gap) - gap + section
    end
    height = height - section + footer
    local x = width < w * 0.43 and w - width - pad or math.floor((w - width) / 2)
    local y = math.floor((h - height) / 2)
    local closeH, closeW = size(28, 8), size(56, 12)
    local l = {
        w = w, h = h, panel = rect(x, y, width, height), pad = pad, gap = gap,
        title = y + header / 2, footer = y + height - footer / 2,
        close = rect(x + width - pad - closeW, y + (header - closeH) / 2, closeW, closeH),
        titleSize = size(25, 10), text = size(14, 3), hint = size(13, 2),
        radius = size(8, 4), icon = size(22, 18), figure = size(24, 11),
        items = {}, headings = {},
    }
    for i = 1, Layout.count do
        local kind, id = Catalog.find(i)
        local row, column = math.floor((id - 1) / Layout.columns), (id - 1) % Layout.columns
        local span = i == Dance.id and width - 2 * pad or cell
        l.items[i] = rect(x + pad + column * (cell + gap), y + tops[kind] + row * (heights[kind] + gap), span, heights[kind])
        l.headings[kind] = y + tops[kind] - section / 2
    end
    return l
end

-- The dance button spans one row. Keep the column of entry when moving across it with the D-pad.
function Layout.vertical(index, direction, column)
    local extra = Layout.columns - 1
    if index == Dance.id then index = index + (column or 1)
    elseif index > Dance.id then index = index + extra end
    index = (index - 1 + direction * Layout.columns) % (Layout.count + extra) + 1
    if index < Dance.id then return index end
    if index > Dance.id + extra then return index - extra end
    return Dance.id, index - Dance.id
end

function Layout.itemAt(layout, x, y)
    for i, area in ipairs(layout.items) do
        if UI.hit(area, x, y) then return i end
    end
end

return Layout
