local Dressing = require("games.linden.editor.dressing")
local Layout = require("games.linden.editor.layout")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local UI = require("games.linden.ui.panel")
local Panel = {}
local rect, label = Layout.rect, UI.label
local paper, soft, mint = 0xfff9ee, 0xb2c5c6, 0x8ce3c2
local ink, border = 0x11232a, 0x365057

-- Keep selection, paging and the full set of swatch families usable on a small window.
function Panel.layout(picker, l)
    local small, width = l.compact, l.size
    local top, gap, nav = small and 49 or 76, small and 5 or 8, small and 25 or 36
    if picker.piece then gap, nav = small and 4 or 6, small and 21 or 29 end
    l.titleY, l.groups = top / 2, {}
    l.gallery = picker.role ~= nil
    l.reset = rect(l.x + width * 0.62, top, width * 0.38, nav)
    top = top + nav + gap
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
    buttons(picker.groups, picker.group)
    l.previous = rect(l.x, l.footer - nav - gap, nav * 1.65, nav)
    l.next = rect(l.x + width - l.previous.w, l.previous.y, l.previous.w, nav)
    local space = l.previous.y - top
    local columns = width < 325 and 2 or 3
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
        local text = picker.catalogue.labels[id]
        local cy = (r.y + r.h + r.image.y + r.image.h) / 2
        label(fonts.bold, text, r.cx, cy, size - 1, selected and mint or paper, r.w - 12, "center")
    end
    picker.tiles = visible
end

function Panel.draw(picker, l, fonts, renderer)
    local size, title = l.compact and 14 or 17, l.compact and 23 or 34
    local cat, reset = picker.catalogue, l.reset
    local brand = picker.groups[picker.group].brand
    label(fonts.serif, brand and cat.title .. " · " .. brand or cat.title, l.x, l.titleY, title, paper, l.size * 0.98)
    label(fonts.bold, cat.labels[picker:chosen()], l.x, reset.cy, size, mint, reset.x - l.x - 6)
    local clear = (picker.role or picker.piece) and "R   Original" or Dressing.toggleable(cat.field) and "R   Ablegen" or "R   Zurücksetzen"
    UI.button(fonts.bold, reset, clear, false, l.compact)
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
    UI.button(fonts.bold, l.cancel, "Abbrechen", false, l.compact)
    UI.button(fonts.bold, l.save, "Übernehmen", true, l.compact)
end

return Panel
