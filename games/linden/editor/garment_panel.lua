local Dressing = require("games.linden.editor.dressing")
local Ownership = require("games.linden.character.ownership")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local UI = require("games.linden.ui.panel")
local Panel = {}
local paper, soft, ink, mint, gold = 0xfff9ee, 0xb2c5c6, 0x11232a, 0x8ce3c2, 0xffcf8f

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

-- An empty place explains the next step in the space its colours and patterns will use later.
function Panel.hint(l, look, section)
    if Style[section].pieces or Style[section].fitting or not Slots.empty(look, Style[section][1][1]) then return end
    local row, small = l.rows[1], l.compact
    local y = row.y + row.h + (small and 10 or 22)
    local height = math.min(l.note - y - (small and 10 or 20), small and 96 or 138)
    l.empty = UI.rect(l.x, y, l.size, height)
    local button = small and 28 or 40
    l.pick = UI.rect(l.x + 12, y + height - button - (small and 8 or 14), l.size - 24, button)
end

-- Count what the shop hands over, with pieces apart from mere colours and patterns.
local function purchase(editor)
    local pieces, finishes = 0, 0
    for _, section in ipairs(Style) do
        for i, row in ipairs(section) do
            for _, field in ipairs(row.fields or {row[1]}) do
                if not Ownership.has(editor.profile.owned, field, editor.draft[field]) then
                    if i == 1 or section.pieces then pieces = pieces + 1 else finishes = finishes + 1 end
                end
            end
        end
    end
    return pieces, finishes
end

local function plural(count, one, many)
    return count == 1 and one or count .. " " .. many
end

-- Say in one line what leaving with the main button will do.
local function outcome(editor)
    if Style[editor.section].fitting then
        if editor.section == 35 and editor.draft.body == 1 then return "Bei dieser Figur bleibt die Brust ohne Futter." end
        return "Sichtbar unter Netz, Spitze und dünner Wäsche, wenn nichts darunter liegt."
    end
    if editor.sheet then
        local changed = #editor.history.past > 0
        return changed and "Noch nicht gespeichert. Mit „Outfit speichern“ ziehst du dich um."
            or "Hier siehst du nur Teile aus deinem Schrank."
    end
    if editor.mode ~= "shop" or not editor.profile then return "Pfeile blättern. Ein Klick auf den Namen zeigt alle Teile." end
    local pieces, finishes = purchase(editor)
    if pieces + finishes == 0 then return "Alles, was du trägst, hängt schon in deinem Schrank." end
    local list = {}
    if pieces > 0 then list[#list + 1] = plural(pieces, "1 neues Teil", "neue Teile") end
    if finishes > 0 then list[#list + 1] = plural(finishes, "1 neue Farbe", "neue Farben und Muster") end
    local verb = pieces + finishes == 1 and " kommt" or " kommen"
    return table.concat(list, " und ") .. verb .. " in deinen Schrank."
end

local function empty(editor, l, size)
    local fonts, r, pick = editor.fonts, l.empty, l.pick
    local sheet = editor.sheet
    local count = sheet and #sheet:owned(l.rows[1].id) - 1
    local title, text, action = "Hier trägst du noch nichts.", "Such dir ein Teil aus und probiere es an.", "Alle Teile ansehen"
    if #Style[editor.section] > 1 then text = "Farbe und Muster kannst du danach wählen." end
    if sheet and count < 1 then
        title, text, action = "Dafür hast du noch nichts im Schrank.", "Neue Teile bekommst du im Kleiderladen.", nil
    elseif sheet then
        text = plural(count, "Ein passendes Teil liegt", "passende Teile liegen") .. " in deinem Schrank."
        action = "Im Schrank nachsehen"
    end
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

local function switch(font, areas, size)
    local first = areas[1]
    if not first then return end
    overlay.rect(first.x, first.y, first.w * #areas, first.h, 8, 0x1a3037)
    for i, r in ipairs(areas) do
        local hot = UI.hit(r, input.position())
        if r.selected or hot then overlay.rect(r.x+2, r.y+2, r.w-4, r.h-4, 6, r.selected and mint or 0x365057) end
        UI.label(font, i .. "   " .. r.label, r.cx, r.cy, size, r.selected and ink or soft, r.w-10, "center")
    end
end

function Panel.draw(editor, l)
    local fonts, small = editor.fonts, l.compact
    local slot, size = Slots.of(editor.section), small and 13 or 16
    local worn = Slots.worn(editor.draft, slot)
    UI.label(fonts.serif, slot.name, l.x, l.slot.cy, small and 20 or 28, paper, l.size * 0.6)
    local status = #worn == 0 and "Frei" or #worn > 1 and #worn .. " angelegt" or "Angezogen"
    if editor.mode == "shop" and editor.profile and #worn == 1 then
        local field = worn[1].field
        local slotted = {Dressing.slot(field, Dressing.value(editor.draft, field))}
        status = Ownership.has(editor.profile.owned, unpack(slotted)) and "Im Schrank" or "Neu"
    end
    UI.label(fonts.bold, status, l.x + l.size, l.slot.cy, size, status == "Neu" and gold or #worn > 0 and mint or soft, l.size * 0.38, "right")
    switch(fonts.bold, l.sections, size)
    if l.empty then empty(editor, l, size) end
    UI.label(fonts.body, outcome(editor), l.x, l.note, small and 12 or 15, soft, l.size)
end

return Panel
