local Money = require("games.linden.economy.money")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local UI = require("games.linden.ui.panel")
local ZoneRows = require("games.linden.editor.zone_rows")
local Panel = {}
local paper, soft, ink, mint = 0xfff9ee, 0xb2c5c6, 0x11232a, 0x8ce3c2

-- Name the selected place once. A place with several categories gets one compact switch below.
function Panel.head(l, section, y)
    local slot, small = Slots.of(section), l.compact
    local height, bar, gap = small and 22 or 36, small and 25 or 36, small and 4 or 10
    l.slot = UI.rect(l.x, y, l.size, height)
    l.note = l.footer - (small and 11 or 19)
    y = y + height + gap
    if #slot > 1 then
        local width = l.size / #slot
        for i, target in ipairs(slot) do
            local r = UI.rect(l.x + (i-1) * width, y, width, bar)
            r.target, r.label, r.selected = target, Style[target].title, target == section
            l.sections[i] = r
        end
        y = y + bar + gap
    end
    return y
end

local function known(lists, selected)
    for _, list in ipairs(lists) do
        for _, zone in ipairs(list) do
            if zone == selected then return zone end
        end
    end
    return lists[1][1]
end

-- A cut with more than its plain cloth gets a switch between its zones and one between its places for appliques.
-- Another cut may lack the last one.
function Panel.zones(l, zones, places, selected, y)
    l.zones, l.bars = {}, {}
    if #zones + #places < 2 then return y end
    selected = known({zones, places}, selected)
    local bar, gap = l.compact and 25 or 36, l.compact and 4 or 10
    for _, list in ipairs({zones, places}) do
        local width, areas = l.size / #list, {}
        for i, zone in ipairs(list) do
            local r = UI.rect(l.x + (i-1) * width, y, width, bar)
            r.zone, r.label, r.selected = zone, ZoneRows.names[zone], zone == selected
            areas[i], l.zones[#l.zones + 1] = r, r
        end
        if #areas > 0 then
            l.bars[#l.bars + 1] = areas
            y = y + bar + gap
        end
    end
    return y
end

-- An empty place explains the next step in the space its colours and patterns will use later.
function Panel.hint(l, look, section)
    if Style[section].pieces or not Slots.empty(look, Style[section][1][1]) then return end
    local row, small = l.rows[1], l.compact
    local y = row.y + row.h + (small and 10 or 22)
    local height = math.min(l.note - y - (small and 10 or 20), small and 96 or 138)
    l.empty = UI.rect(l.x, y, l.size, height)
    local button = small and 28 or 40
    l.pick = UI.rect(l.x + 12, y + height - button - (small and 8 or 14), l.size - 24, button)
end

-- Say in one line what leaving with the main button will do.
local function outcome(editor)
    local total, count = 0, 0
    for _, order in ipairs(editor.profile and editor:orders() or {}) do total, count = total + order.price, count + 1 end
    if count == 0 then return "Pfeile blättern. Ein Klick auf den Namen zeigt alles." end
    return ("%s nähen lassen für %s."):format(count == 1 and "Ein Stück" or count .. " Stücke", Money.format(total))
end

local function empty(editor, l, size)
    local fonts, r, pick = editor.fonts, l.empty, l.pick
    local title, text, action = "Hier trägst du noch nichts.", "Such dir einen Schnitt aus.", "Alle Schnitte ansehen"
    if #Style[editor.section] > 1 then text = "Stoff und Farbe wählst du danach." end
    overlay.rect(r.x, r.y, r.w, r.h, 9, 0x1a3037)
    local space = (action and pick.y or r.y + r.h) - r.y
    UI.label(fonts.bold, title, r.cx, r.y + space * 0.32, size, paper, r.w - 20, "center")
    UI.label(fonts.body, text, r.cx, r.y + space * 0.68, size - 1, soft, r.w - 20, "center")
    if action then UI.button(fonts.bold, pick, action, false, l.compact) end
end

-- Show whose wardrobe this is, or the released fresh start in its place.
function Panel.owner(editor, l)
    local profile, r, size = editor.profile, l.random, l.compact and 14 or 17
    if profile.reset then return UI.button(editor.fonts.bold, r, "N   Neuanfang", false, l.compact) end
    local text = ("%s   ·   %d"):format(profile.name, profile.age)
    UI.label(editor.fonts.bold, text, r.x + r.w, r.cy, size, mint, r.w, "right")
end

local function switch(font, areas, size, numbered)
    local first = areas[1]
    if not first then return end
    overlay.rect(first.x, first.y, first.w * #areas, first.h, 8, 0x1a3037)
    for i, r in ipairs(areas) do
        local hot = UI.hit(r, input.position())
        if r.selected or hot then overlay.rect(r.x+2, r.y+2, r.w-4, r.h-4, 6, r.selected and mint or 0x365057) end
        UI.label(font, (numbered and i .. "   " or "") .. r.label, r.cx, r.cy, size, r.selected and ink or soft, r.w-10, "center")
    end
end

function Panel.draw(editor, l)
    local fonts, small = editor.fonts, l.compact
    local slot, size = Slots.of(editor.section), small and 13 or 16
    local worn = Slots.worn(editor.draft, slot)
    UI.label(fonts.serif, slot.name, l.x, l.slot.cy, small and 20 or 28, paper, l.size * 0.6)
    local status = #worn == 0 and "Frei" or #worn > 1 and #worn .. " angelegt" or "Angezogen"
    UI.label(fonts.bold, status, l.x + l.size, l.slot.cy, size, #worn > 0 and mint or soft, l.size * 0.38, "right")
    switch(fonts.bold, l.sections, size, true)
    for _, areas in ipairs(l.bars or {}) do switch(fonts.bold, areas, size) end
    if l.empty then empty(editor, l, size) end
    UI.label(fonts.body, outcome(editor), l.x, l.note, small and 12 or 15, soft, l.size)
end

return Panel
