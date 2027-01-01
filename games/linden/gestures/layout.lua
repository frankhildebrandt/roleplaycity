local Catalog = require("games.linden.gestures.catalog")
local UI = require("games.linden.ui.panel")
local Layout = {columns = 3, count = Catalog.before(), rows = {}}
local rect = UI.rect

-- Areas share a single row, every other kind fills lines of three. Each row lists its cells in the palette.
for _, kind in ipairs(Catalog.kinds) do
    local first, count = Catalog.before(kind), #Catalog[kind]
    local perRow = kind == "area" and count or Layout.columns
    for start = 1, count, perRow do
        local row = {kind = kind}
        for i = start, math.min(count, start + perRow - 1) do row[#row + 1] = first + i end
        Layout.rows[#Layout.rows + 1] = row
    end
end

-- Start a new section with a heading above it. The areas belong to the gestures.
local function opens(row)
    local previous = Layout.rows[row - 1]
    local kind = Layout.rows[row].kind
    return previous and previous.kind ~= kind and kind ~= "area"
end

-- Use logical pixels for both drawing and input. Leave the avatar in view on wide screens.
function Layout.new()
    local w, h = window.size()
    local scale = math.max(0, math.min(1.3, (h - 420) / 360))
    local function size(base, extra) return math.floor(base + scale * extra + 0.5) end
    local pad, gap = size(12, 10), size(3, 4)
    local header, section, footer = size(36, 33), size(23, 22), size(28, 23)
    local heights = {emote = size(38, 35), area = size(38, 35), walk = size(32, 21), seat = size(32, 21)}
    local cell = size(132, 21)
    local inner = cell * Layout.columns + (Layout.columns - 1) * gap
    local width = inner + 2 * pad
    local tops, headings, height = {}, {}, header
    for i, row in ipairs(Layout.rows) do
        if opens(i) then
            height = height - gap + section
            headings[row.kind] = height - section / 2
        end
        tops[i], height = height, height + heights[row.kind] + gap
    end
    height = height - gap + footer
    local x = width < w * 0.43 and w - width - pad or math.floor((w - width) / 2)
    local y = math.floor((h - height) / 2)
    local closeH, closeW = size(28, 8), size(56, 12)
    local l = {
        w = w, h = h, panel = rect(x, y, width, height), pad = pad, gap = gap,
        title = y + header / 2, footer = y + height - footer / 2, header = header, foot = footer,
        close = rect(x + width - pad - closeW, y + (header - closeH) / 2, closeW, closeH),
        titleSize = size(25, 10), text = size(14, 3), hint = size(13, 2),
        radius = size(8, 4), icon = size(22, 18), figure = size(24, 11),
        items = {}, headings = {},
    }
    for kind, at in pairs(headings) do l.headings[kind] = y + at end
    for i, row in ipairs(Layout.rows) do
        local span = cell
        if row.kind == "area" then span = (inner - (#row - 1) * gap) / #row end
        for column, index in ipairs(row) do
            l.items[index] = rect(x + pad + (column - 1) * (span + gap), y + tops[i], span, heights[row.kind])
        end
    end
    return l
end

local function locate(index)
    for i, row in ipairs(Layout.rows) do
        for column, cell in ipairs(row) do
            if cell == index then return i, column, row end
        end
    end
end

-- A row of areas can hold fewer, wider cells. Keep the column of entry when moving across it with the D-pad.
function Layout.vertical(index, direction, column)
    local i, at, row = locate(index)
    column = column or math.ceil(at * Layout.columns / #row)
    local target = Layout.rows[(i - 1 + direction) % #Layout.rows + 1]
    return target[math.ceil(column * #target / Layout.columns)], column
end

function Layout.itemAt(layout, x, y)
    for i, area in ipairs(layout.items) do
        if UI.hit(area, x, y) then return i end
    end
end

return Layout
