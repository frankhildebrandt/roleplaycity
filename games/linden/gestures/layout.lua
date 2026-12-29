local Catalog = require("games.linden.gestures.catalog")
local UI = require("games.linden.ui.panel")
local Layout = {columns = 3, count = #Catalog.emote + #Catalog.walk}
local gestureRows = #Catalog.emote / Layout.columns
local gaitRows = #Catalog.walk / Layout.columns

local function rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

-- Use logical pixels for both drawing and input. Leave the avatar in view on wide screens.
function Layout.new()
    local w, h = window.size()
    local scale = math.max(0, math.min(1.3, (h - 420) / 360))
    local function size(base, extra) return math.floor(base + scale * extra + 0.5) end
    local pad, gap = size(12, 10), size(4, 4)
    local header, section, footer = size(41, 28), size(34, 20), size(33, 18)
    local gestureH, gaitH = size(53, 41), size(32, 24)
    local cell = size(132, 21)
    local width = cell * Layout.columns + (Layout.columns - 1) * gap + 2 * pad
    local gestures = gestureRows * (gestureH + gap) - gap
    local gaits = gaitRows * (gaitH + gap) - gap
    local height = header + gestures + section + gaits + footer
    local x = width < w * 0.43 and w - width - pad or math.floor((w - width) / 2)
    local y = math.floor((h - height) / 2)
    local top = y + header
    local mid = top + gestures
    local closeH, closeW = size(28, 8), size(56, 12)
    local l = {
        w = w, h = h, panel = rect(x, y, width, height), pad = pad, gap = gap,
        title = y + header / 2, subtitle = mid + section / 2, footer = y + height - footer / 2,
        close = rect(x + width - pad - closeW, y + (header - closeH) / 2, closeW, closeH),
        pair = rect(x + width - pad - closeW - gap - 125, y + (header - closeH) / 2, 125, closeH),
        titleSize = size(25, 10), text = size(14, 3), hint = size(13, 2),
        radius = size(8, 4), icon = size(29, 19), figure = size(24, 11),
        items = {},
    }
    for i = 1, Layout.count do
        local row, column = math.floor((i - 1) / Layout.columns), (i - 1) % Layout.columns
        local left = x + pad + column * (cell + gap)
        if i <= #Catalog.emote then
            l.items[i] = rect(left, top + row * (gestureH + gap), cell, gestureH)
        else
            l.items[i] = rect(left, mid + section + (row - gestureRows) * (gaitH + gap), cell, gaitH)
        end
    end
    return l
end

function Layout.itemAt(layout, x, y)
    for i, area in ipairs(layout.items) do
        if UI.hit(area, x, y) then return i end
    end
end

return Layout
