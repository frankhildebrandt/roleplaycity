local Catalog = require("games.linden.editor.catalog")
local Look = require("games.linden.character.look")
local Layout = {tabs = Catalog.tabs, sections = Catalog.sections}

local function clamp(value, lo, hi)
    return math.floor(math.max(lo, math.min(hi, value)) + 0.5)
end

function Layout.contains(r, x, y)
    return x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h
end

function Layout.rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

local rect = Layout.rect

function Layout.new(page, section)
    local w, h = window.size()
    local side, pad = clamp(w * 0.385, 292, 526), clamp(w * 0.027, 16, 40)
    local stage = w - side
    local x, size = stage + pad, side - 2 * pad
    local compact = h < 620 or side < 410
    local tabsY, tabHeight = clamp(h * 0.125, 53, 118), clamp(h * 0.063, 34, 52)
    local footer = h - clamp(h * 0.128, 62, 115)
    local buttonH = clamp(h * 0.074, 36, 58)
    local buttonY = footer + (h - footer - buttonH) * 0.5
    local zoomW, zoomH = math.min(stage - 30, 259), compact and 36 or 46
    local zoomY = h - zoomH - (compact and 15 or 32)
    local diceW = compact and 110 or 146
    local icon = compact and 31 or 39
    local layout = {
        w = w, h = h, x = x, size = size, stage = stage, compact = compact, footer = footer,
        random = rect(x + size - diceW, (tabsY - tabHeight) / 2 + 3, diceW, tabHeight),
        undo = rect(stage - pad - 2 * icon - 5, pad, icon, icon),
        redo = rect(stage - pad - icon, pad, icon, icon),
        cancel = rect(x, buttonY, size * 0.42, buttonH),
        save = rect(x + size * 0.42 + 10, buttonY, size * 0.58 - 10, buttonH),
        zoom = rect((stage - zoomW) / 2, zoomY, zoomW, zoomH),
        tabs = {}, rows = {}, sections = {}, angles = {},
    }
    for i = 1, #Layout.tabs do
        layout.tabs[i] = rect(x + (i - 1) * size / #Layout.tabs, tabsY, size / #Layout.tabs, tabHeight)
    end
    local entries = Catalog.rows(page, section)
    local start = tabsY + tabHeight + clamp(h * 0.02, 6, 20)
    if page == 3 then
        local groupH = compact and 27 or 38
        for i = 1, #Layout.sections do
            local bw = size / #Layout.sections
            layout.sections[i] = rect(x + (i - 1) * bw, start, bw, groupH)
        end
        local angleH = compact and 28 or 36
        local block = math.min(stage - 30, 310)
        local left = (stage - block) / 2
        for i, factor in ipairs({0.29, 0.29, 0.42}) do
            layout.angles[i] = rect(left, zoomY - angleH - 7, block * factor, angleH)
            left = left + block * factor
        end
        start = start + groupH + clamp(h * 0.019, 5, 20)
    end
    local space = math.min(145, (footer - start - 5) / #entries)
    local rowH = math.min(tabHeight, space * 0.48)
    for i, entry in ipairs(entries) do
        local y = start + (i - 0.5) * space
        local row = rect(x, y - rowH * 0.5 + (compact and 9 or 14), size, rowH)
        row.id, row.label, row.kind, row.options, row.names = unpack(entry)
        row.top = row.y - (compact and 20 or 31)
        row.count = Look.limits[row.id] or #row.options
        row.tight = space < 70
        row.radius = math.min(rowH / 2 - 1, size / #row.options / 2 - 4)
        row.gap = math.min((size - 2 * row.radius - 6) / (#row.options - 1), row.radius * 3.2)
        layout.rows[i] = row
    end
    return layout
end

return Layout
