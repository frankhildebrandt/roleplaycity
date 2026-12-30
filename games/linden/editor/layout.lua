local Catalog = require("games.linden.editor.catalog")
local Details = require("games.linden.character.details")
local Face = require("games.linden.character.face")
local Torso = require("games.linden.character.torso")
local Look = require("games.linden.character.look")
local Kinds = require("games.linden.closet.kinds")
local Slots = require("games.linden.editor.slots")
local Garment = require("games.linden.editor.garment_panel")
local ZoneRows = require("games.linden.editor.zone_rows")
local Layout = {tabs = Catalog.tabs}

local function clamp(value, lo, hi)
    return math.floor(math.max(lo, math.min(hi, value)) + 0.5)
end

function Layout.contains(r, x, y)
    return x >= r.x and y >= (r.top or r.y) and x < r.x + r.w and y < r.y + r.h
end

function Layout.rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

local rect = Layout.rect

-- Lay one row of buttons over the full width.
local function buttons(layout, items, y, height)
    local gap = 4
    local width = (layout.size + gap) / #items
    for i, item in ipairs(items) do
        local area = rect(layout.x + (i - 1) * width, y, width - gap, height)
        area.target, area.label, area.selected = item.target, item.label, item.selected
        layout.sections[#layout.sections + 1] = area
    end
    return y + height + gap
end

-- Move a control beside its label when the window has no room for a line above each one.
local function beside(row, space)
    local label = math.floor(row.w * 0.36)
    row.beside = {x = row.x, w = label - 8}
    row.x, row.w, row.cx = row.x + label, row.w - label, row.x + (row.w + label) / 2
    row.y, row.h = row.cy - space / 2 + 2, space - 4
end

-- Pages of a body part share one button. A second row then offers its pages.
local function sections(layout, page, section, y)
    local count = Catalog.sectionCount(page)
    if count == 1 then return y end
    local areas, pages, current = {}, {}, Catalog.rows(page, section or 1).area
    for i = 1, count do
        local rows = Catalog.rows(page, i)
        if rows.area and (i == 1 or rows.area ~= Catalog.rows(page, i - 1).area) then
            areas[#areas + 1] = {target = i, label = rows.area, selected = rows.area == current}
        end
        if rows.area == current then
            pages[#pages + 1] = {target = i, label = rows.title, selected = i == (section or 1)}
        end
    end
    local height = layout.compact and 26 or 36
    if #areas > 0 then y = buttons(layout, areas, y, height) end
    if #pages > 1 then y = buttons(layout, pages, y, height) end
    return y - 4 + clamp(layout.h * 0.019, 5, 20)
end

-- A slider with named steps counts them. Other sliders only name their two ends.
function Layout.choices(id, kind, options)
    local steps = kind == "slider" and #options > 2
    return steps and #options or Look.limits[id] or #options, steps
end

function Layout.new(page, section, picker, draft, mode, zone)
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
        dense = page == 5 and h < 510,
        random = rect(x + size - diceW, (tabsY - tabHeight) / 2 + 3, diceW, tabHeight),
        undo = rect(stage - pad - 2 * icon - 5, pad, icon, icon),
        redo = rect(stage - pad - icon, pad, icon, icon),
        cancel = rect(x, buttonY, size * 0.42, buttonH),
        save = rect(x + size * 0.42 + 10, buttonY, size * 0.58 - 10, buttonH),
        zoom = rect((stage - zoomW) / 2, zoomY, zoomW, zoomH),
        tabs = {}, rows = {}, sections = {}, angles = {},
    }
    if page == 3 or page == 4 then
        layout.facial = page == 3
        local angleH = compact and 28 or 36
        local block = math.min(stage - 30, 310)
        local left = (stage - block) / 2
        local widths = layout.facial and {0.29, 0.29, 0.42} or {1/3, 1/3, 1/3}
        for i, factor in ipairs(widths) do
            layout.angles[i] = rect(left, zoomY - angleH - 7, block * factor, angleH)
            left = left + block * factor
        end
    end
    if picker and not picker.goods then return picker:layout(layout) end
    for i = 1, #Layout.tabs do
        layout.tabs[i] = rect(x + (i - 1) * size / #Layout.tabs, tabsY, size / #Layout.tabs, tabHeight)
    end
    if mode == "sheet" or mode == "shop" or mode == "tailor" then layout.tabs = {} end
    if picker then
        layout.fontSize = compact and 15 or 19
        return picker:layout(layout, tabsY + (#layout.tabs > 0 and tabHeight + clamp(h * 0.02, 6, 20) or -4))
    end
    if mode == "tailor" then layout.roles = rect(x, tabsY, size, tabHeight) end
    local tailor = mode == "tailor" and page == 5
    local entries = tailor and ZoneRows.of(draft, section, zone)
        or page == 5 and draft and Slots.visible(draft, section or 1)
        or Catalog.rows(page, section)
    local top = tabsY + (mode == "sheet" and -4 or tabHeight + clamp(h * 0.02, 6, 20))
    local start = page == 5 and Garment.head(layout, section or 1, top) or sections(layout, page, section, top)
    if tailor then
        start = Garment.zones(layout, ZoneRows.zones(draft, section), ZoneRows.places(draft, section), zone, start)
     end
    local count = #entries
    local floor = layout.note and layout.note - (compact and 9 or 14) or footer
    local space = math.min(page == 5 and 104 or 145, (floor - start - 5) / count)
    local rowH = math.min(tabHeight, space * 0.48)
    local labelH = math.min(compact and 20 or 31, space - rowH - (layout.dense and 3 or 4))
    local crowded = page == 5 and labelH < 14
    layout.fontSize = crowded and 12 or clamp(labelH - 2, 10, compact and 15 or 19)
    for i = 1, count do
        local entry = entries[i]
        local y = start + (i - 0.5) * space
        local row = rect(x, y + (crowded and -rowH or labelH - rowH) / 2, size, rowH)
        if crowded then beside(row, space) end
        row.id, row.label, row.kind, row.options, row.names = unpack(entry)
        row.allows, row.fabric = entry.allows, entry.fabric
        if row.kind == "swatches" and (#row.options > 16 or size / #row.options < 22) then
            row.kind, row.palette, row.options = "stepper", row.options, row.names
        end
        if entry.catalogue or row.palette and #row.palette > 16 or page == 5 and row.kind == "stepper" then
            row.open = rect(row.x + (crowded and 32 or 40), row.y, row.w - (crowded and 64 or 80), row.h)
        end
        row.top = crowded and row.y or row.y - labelH
        row.count, row.steps = Layout.choices(row.id, row.kind, row.options)
        row.reset = Face.neutral[row.id] or row.id == "neckline" and 1
            or row.kind == "slider" and (row.count + 1) / 2 or entries.reset
        row.precision = Details.scale[row.id]
        row.inset = row.precision and 7 or 0
        if Torso.legacy[row.id] then row.reset = Torso.neutral end
        if page == 5 then
            row.reset = row.steps and 0 or Kinds.empty(row.id)
            if row.open and not crowded then
                local span = compact and 61 or 80
                row.clear = rect(x + size - span, row.top, span, labelH)
            end
        end
        row.tight = space < 70
        if row.kind == "swatches" then
            row.radius = math.min(row.h / 2 - 1, row.w / #row.options / 2 - 4)
            row.gap = math.min((row.w - 2 * row.radius - 6) / (#row.options - 1), row.radius * 3.2)
        end
        layout.rows[i] = row
    end
    if page == 5 and draft then Garment.hint(layout, draft, section or 1) end
    return layout
end

return Layout
