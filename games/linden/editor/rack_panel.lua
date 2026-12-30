local Makers = require("games.linden.closet.makers")
local Money = require("games.linden.economy.money")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local UI = require("games.linden.ui.panel")
local Panel = {}
local rect, label = UI.rect, UI.label
local paper, soft, mint, gold = 0xfff9ee, 0xb2c5c6, 0x8ce3c2, 0xffcf8f
local ink, border = 0x11232a, 0x365057

local empty = {
    sheet = {"Dafür hängt noch nichts im Schrank.", "Neue Stücke gibt es in den Läden und beim Schneider."},
    shop = {"Das führt dieser Laden nicht.", "Sieh dich an einem anderen Platz um."},
    start = {"Das gibt es später in den Läden.", "Für den Anfang reicht schlichte Kleidung."},
}

local function buttons(l, list, y, height, gap, most)
    local areas = {}
    for i, item in ipairs(list) do
        local columns = math.min(#list, most)
        local column = (i - 1) % columns
        local step = (l.size + gap) / columns
        local r = rect(l.x + column * step, y + math.floor((i - 1) / columns) * (height + gap), step - gap, height)
        r.name, r.field, r.value = item.name, item.field, item.value
        areas[i] = r
    end
    local lines = #list > 0 and math.ceil(#list / math.min(#list, most)) or 0
    return areas, y + lines * (height + gap)
end

-- Head, optional places and manners of wearing, then as many pictures as the window can show.
function Panel.layout(rack, l, top)
    local small = l.compact
    local gap, bar = small and 4 or 8, small and 23 or 33
    local head = small and 24 or 40
    l.title = rect(l.x, top, l.size, head)
    local clear = small and 84 or 122
    l.reset = rect(l.x + l.size - clear, l.title.cy - bar / 2, clear, bar)
    l.sets = rack.sets and rect(l.reset.x - clear * 0.8 - gap, l.reset.y, clear * 0.8, bar)
    top = top + head + gap
    l.places, top = buttons(l, rack:places(), top, bar, gap, 5)
    l.manners, top = buttons(l, rack:manners(), top, bar, gap, 3)
    l.previous = rect(l.x, l.footer - bar - gap, bar * 1.65, bar)
    l.next = rect(l.x + l.size - l.previous.w, l.previous.y, l.previous.w, bar)
    local space = l.previous.y - top - gap
    rack.columns = l.size < 290 and 2 or 3
    local rows = math.max(1, math.min(3, math.floor(space / (small and 104 or 168))))
    rack.capacity = rack.columns * rows
    rack.first = 1 + math.floor((rack.first - 1) / rack.capacity) * rack.capacity
    l.cards = {}
    local w, h = (l.size + gap) / rack.columns, (space + gap) / rows
    for i = 0, math.min(rack.capacity, #rack.items - rack.first + 1) - 1 do
        local r = rect(l.x + i % rack.columns * w, top + math.floor(i / rack.columns) * h, w - gap, h - gap)
        r.image = rect(r.x + 4, r.y + 4, r.w - 8, r.h - (small and 40 or 54))
        l.cards[i + 1] = r
    end
    l.space = rect(l.x, top, l.size, space)
    return l
end

local function choice(font, r, selected, size)
    local hot = UI.hit(r, input.position())
    overlay.rect(r.x, r.y, r.w, r.h, 6, selected and mint or hot and border or 0x243b42)
    label(font, r.name, r.cx, r.cy, size, selected and ink or soft, r.w - 8, "center")
end

local function arrow(r, direction, enabled)
    overlay.rect(r.x, r.y, r.w, r.h, 7, enabled and UI.hit(r, input.position()) and border or 0x243b42)
    for _, dy in ipairs({-5, 5}) do
        overlay.line(r.cx - direction * 3, r.cy + dy, r.cx + direction * 2, r.cy, 2, enabled and mint or 0x647880)
    end
end

local function caption(rack, item)
    if not item.set and (item.price or 0) == 0 then return Makers[item.maker], soft end
    local price = rack:price(item)
    if not price then return Makers[item.maker] .. "   Im Schrank", mint end
    return Makers[item.maker] .. "   " .. Money.format(price), gold
end

local function card(rack, r, item, fonts, renderer, size, visible)
    local selected, hot = rack:wears(item), UI.hit(r, input.position())
    overlay.rect(r.x, r.y, r.w, r.h, 9, selected and mint or hot and 0x678982 or border)
    overlay.rect(r.x+2, r.y+2, r.w-4, r.h-4, 8, selected and 0x244643 or 0x1c333a)
    Tiles.draw(rack:photo(item), renderer, r.image, item.content .. rack.place, visible)
    local bottom = r.image.y + r.image.h
    local line = (r.y + r.h - bottom) / 2
    label(fonts.bold, item.name, r.cx, bottom + line * 0.62, size, selected and mint or paper, r.w - 12, "center")
    local note, color = caption(rack, item)
    label(fonts.body, note, r.cx, bottom + line * 1.42, size - 1, color, r.w - 12, "center")
end

function Panel.draw(rack, l, fonts, renderer)
    local small, size = l.compact, l.compact and 13 or 15
    label(fonts.serif, rack:heading(), l.x, l.title.cy, small and 20 or 28, paper, (l.sets or l.reset).x - l.x - 12)
    if l.sets then UI.button(fonts.bold, l.sets, "G   Sets", rack.open, small) end
    if not rack.open and rack.editor:dressed(rack.slot) then UI.button(fonts.bold, l.reset, "R   Ablegen", false, small) end
    for i, r in ipairs(l.places) do choice(fonts.bold, r, i == rack.place, size - 1) end
    for _, r in ipairs(l.manners) do choice(fonts.bold, r, rack.editor.draft[r.field] == r.value, size - 1) end
    if #rack.items == 0 then
        local lines = empty[rack.editor.mode] or empty.start
        label(fonts.bold, lines[1], l.space.cx, l.space.cy - 12, size + 1, paper, l.size - 20, "center")
        label(fonts.body, lines[2], l.space.cx, l.space.cy + 12, size, soft, l.size - 20, "center")
        rack.tiles = {}
        return
    end
    local visible = {}
    for i, r in ipairs(l.cards) do card(rack, r, rack.items[rack.first + i - 1], fonts, renderer, size, visible) end
    rack.tiles = visible
    local last = rack.first + #l.cards - 1
    arrow(l.previous, -1, rack.first > 1)
    arrow(l.next, 1, last < #rack.items)
    local count = ("%d bis %d von %d"):format(rack.first, last, #rack.items)
    label(fonts.body, count, l.x + l.size / 2, l.next.cy, size, soft, l.size - 2 * l.next.w, "center")
end

return Panel
