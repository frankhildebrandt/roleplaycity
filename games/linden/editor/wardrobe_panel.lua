local Garments = require("games.linden.editor.garment_groups")
local Layout = require("games.linden.editor.layout")
local Slots = require("games.linden.editor.slots")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local UI = require("games.linden.ui.panel")
local Panel = {}
local rect, label = Layout.rect, UI.label
local paper, soft, mint = 0xfff9ee, 0xb2c5c6, 0x8ce3c2
local ink, border = 0x11232a, 0x365057

-- Three equal segments switch the sorting without touching the trial.
local function arrangements(picker, l, y, height)
    l.arrangements = {}
    local width = l.size / #picker.arrangements
    for n, kind in ipairs(picker.arrangements) do
        local r = rect(l.x + (n-1) * width, y, width, height)
        r.key, r.name, r.selected = kind.key, kind.name, kind.key == picker.arrangement
        l.arrangements[n] = r
    end
    return #picker.arrangements > 0
end

-- Keep selection, paging and the full set of swatch families usable on a small window.
function Panel.layout(picker, l)
    local small, width = l.compact, l.size
    local crowded = picker.related and #picker.arrangements > 0
    local top, gap, nav = small and 45 or 78, small and 4 or 7, small and (crowded and 21 or 24) or crowded and 31 or 36
    l.titleY, l.groups = top / 2, {}
    l.gallery = picker.role ~= nil
    local clear = small and 84 or 126
    l.reset = rect(l.x + width - clear, l.titleY - nav / 2, clear, nav)
    local function buttons(groups, active, related)
        if not groups or #groups < 2 then return end
        local columns = math.ceil(#groups / math.ceil(#groups / 4))
        for i, group in ipairs(groups) do
            local column = (i-1) % columns
            local count = math.min(columns, #groups - i + column + 1)
            local step = (width + gap) / count
            local r = rect(l.x + column * step, top, step - gap, nav)
            r.index, r.name, r.selected, r.related = i, group.name, i == active, related
            l.groups[#l.groups+1] = r
            if column == count-1 then top = top + nav + gap end
        end
        top = top + gap
    end
    buttons(picker.related, picker.current, true)
    if arrangements(picker, l, top, nav) then top = top + nav + gap end
    buttons(picker.groups, picker.group)
    l.previous = rect(l.x, l.footer - nav - gap, nav * 1.65, nav)
    l.next = rect(l.x + width - l.previous.w, l.previous.y, l.previous.w, nav)
    local space = l.previous.y - top
    local columns = width < 290 and 2 or 3
    if picker.print or picker.motif or picker.palette then columns = 3 end
    local rows = math.max(1, math.min(3, math.floor(space / (small and 91 or 141))))
    picker.columns, picker.capacity = columns, columns * rows
    picker.first = 1 + math.floor((picker.first - 1) / picker.capacity) * picker.capacity
    local w, h = (width + gap) / columns, space / rows
    for i = 0, math.min(picker.capacity, #picker.ids - picker.first + 1) - 1 do
        local r = rect(l.x + i % columns * w, top + math.floor(i / columns) * h, w - gap, h - gap)
        r.image = rect(r.x + 4, r.y + 4, r.w - 8, r.h - (small and 27 or 35))
        l.rows[i + 1] = r
    end
    return l
end

local function arrow(r, direction, enabled)
    local color = enabled and UI.hit(r, input.position()) and border or 0x243b42
    overlay.rect(r.x, r.y, r.w, r.h, 7, color)
    for _, dy in ipairs({-5, 5}) do
        overlay.line(r.cx - direction * 3, r.cy + dy, r.cx + direction * 2, r.cy, 2, enabled and mint or 0x647880)
    end
end

local function cards(picker, l, fonts, renderer, size)
    local visible = {}
    for i, r in ipairs(l.rows) do
        local index = picker.first + i - 1
        local id, selected = picker.ids[index], picker.index == index
        local hot = UI.hit(r, input.position())
        overlay.rect(r.x, r.y, r.w, r.h, 9, selected and mint or hot and 0x678982 or border)
        overlay.rect(r.x+2, r.y+2, r.w-4, r.h-4, 8, selected and 0x244643 or 0x1c333a)
        Tiles.draw(picker, renderer, r.image, id, visible)
        if picker.shop and id ~= picker.empty then
            local owned = picker:status(id) == "Im Schrank"
            local w = owned and 18 or 34
            local x, y = r.image.x + 3, r.image.y + 3
            overlay.rect(x, y, w, 18, 5, 0xee11232a)
            if owned then
                overlay.line(x+4, y+9, x+8, y+13, 2, mint)
                overlay.line(x+8, y+13, x+14, y+5, 2, mint)
            else
                label(fonts.bold, "Neu", x+w/2, y+9, 12, 0xffc399, w-5, "center")
            end
        end
        local text = picker.catalogue.labels[id]
        local cy = (r.y + r.h + r.image.y + r.image.h) / 2
        label(fonts.bold, text, r.cx, cy, size - 1, selected and mint or paper, r.w - 12, "center")
    end
    picker.tiles = visible
end

-- The bar reads as one switch, unlike the separate filter buttons below it.
local function switch(font, areas, size)
    local first = areas[1]
    if not first then return end
    overlay.rect(first.x, first.y, first.w * #areas, first.h, 8, 0x1a3037)
    for _, r in ipairs(areas) do
        local hot = UI.hit(r, input.position())
        if r.selected or hot then overlay.rect(r.x+2, r.y+2, r.w-4, r.h-4, 6, r.selected and 0x3e6162 or border) end
        label(font, r.name, r.cx, r.cy, size, r.selected and mint or soft, r.w-10, "center")
    end
end

function Panel.draw(picker, l, fonts, renderer)
    local size, title = l.compact and 14 or 17, l.compact and 21 or 32
    local cat, reset = picker.catalogue, l.reset
    local place = Slots.entry(cat.field)
    local garment = place and place.garment
    local id = picker:chosen()
    local brand = Garments.brands[cat.field] and Garments.brands[cat.field][id]
    local note = cat.labels[id]
    for _, detail in ipairs({picker:status(id) or false, brand or false}) do
        if detail then note = note .. "   ·   " .. detail end
    end
    local width = reset.x - l.x - 10
    label(fonts.serif, cat.title, l.x, l.titleY - (l.compact and 8 or 12), title, paper, width)
    label(fonts.bold, note, l.x, l.titleY + (l.compact and 11 or 17), size-1, mint, width)
    if id ~= picker.empty then
        local clear = not picker.role and garment and "Ablegen" or "Original"
        UI.button(fonts.bold, reset, "R   " .. clear, false, l.compact)
    end
    switch(fonts.bold, l.arrangements, size-1)
    for _, r in ipairs(l.groups) do
        local hot = UI.hit(r, input.position())
        local chosen = r.related and 0x8dbbc7 or mint
        overlay.rect(r.x, r.y, r.w, r.h, 6, r.selected and chosen or hot and border or 0x243b42)
        label(fonts.bold, r.name, r.cx, r.cy, size-1, r.selected and ink or soft, r.w - 8, "center")
    end
    cards(picker, l, fonts, renderer, size)
    local last = picker.first + #l.rows - 1
    arrow(l.previous, -1, picker.first > 1)
    arrow(l.next, 1, last < #picker.ids)
    local count = ("%d bis %d von %d"):format(picker.first, last, #picker.ids)
    label(fonts.body, count, l.x + l.size / 2, l.next.cy, size, soft, l.size - 2*l.next.w, "center")
    overlay.rect(l.x, l.footer, l.size, 1, 0, border)
    UI.button(fonts.bold, l.cancel, "Zurück", false, l.compact)
    UI.button(fonts.bold, l.save, (picker.role or garment) and "Anziehen" or "Auswählen", true, l.compact)
end

return Panel
