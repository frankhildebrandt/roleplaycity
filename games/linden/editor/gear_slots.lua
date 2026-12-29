local Closure = require("games.linden.editor.coat_closure")
local Dressing = require("games.linden.editor.dressing")
local Icons = require("games.linden.editor.gear_icons")
local Ownership = require("games.linden.character.ownership")
local Pieces = require("games.linden.character.separates")
local Style = require("games.linden.editor.style")
local UI = require("games.linden.ui.panel")
local Slots = {}

-- One physical slot may draw from several catalogues, including the original clothing IDs.
local slots = {
    {"Kopf", "hat", "hat", "headwear", "mascotHead"},
    {"Hals", "neck", "neck"},
    {"Jacke", "jacket", "jacket", "coat"},
    {"Oberteil", "top", "top", "shirt"},
    {"Unterhemd", "vest", "vest"},
    {"Wäsche oben", "foundation", "foundation", "swimTop", "suit"},
    {"Hände", "gloves", "gloves", "armwear"},
    {"Armschmuck", "wrist", "wristL", "wristR"},
    {"Brille", "glasses", "glasses", "eyewear"},
    {"Einteiler", "dress", "dress", "costume"},
    {"Überziehshorts", "shorts", "shorts"},
    {"Unterteil", "trousers", "trousers", "trouserCut", "skirt"},
    {"Wäsche unten", "briefs", "briefs", "swimBottom", "lower", "suit"},
    {"Strümpfe", "hosiery", "stockingLength"},
    {"Socken", "socks", "socks"},
    {"Schuhe", "shoes", "shoePair"},
    {"Gürtel", "belt", "belt"},
    {"Maske", "mask", "mask"},
}
local labels = {glasses = "Klassisch", hat = "Klassisch", suit = "Badeanzug", swimTop = "Bikinitop", swimBottom = "Badehose", lower = "Boxer",
    foundation = "BH", briefs = "Slips", jacket = "Sakkos", coat = "Jacken", trousers = "Jeans",
    socks = "Socken", trouserCut = "Hosen", wristL = "Links", wristR = "Rechts"}
local entries = {}
for section, rows in ipairs(Style) do
    for i, row in ipairs(rows) do
        entries[row[1]] = {section = section, row = i, labels = row[4], name = labels[row[1]] or rows.title}
    end
end

local function worn(look, slot)
    if slot[2] == "hat" then
        local cut = require("games.linden.character.costumes").head(look)
        if cut then return "mascotHead", entries.costume.labels[cut] end
    end
    for i = 3, #slot do
        local field = slot[i]
        local value = Dressing.value(look, field)
        if field ~= "mascotHead" and value ~= Ownership.empty(field) then return field, entries[field].labels[value] end
    end
    return slot[3]
end

-- Share the footer with the zoom control, stacking the two buttons on narrow screens.
local function closure(editor, l, small)
    local view = editor.preview.view
    if editor.preview.zoom >= 0.5 and view ~= "jacket" and view ~= "full" and view ~= "torso" and view ~= "shirt" then return end
    local label = Closure.label(editor.draft)
    if not label then return end
    local zoom = l.zoom
    local footer = zoom.w > 0 and zoom or l.back
    local w, h = math.min(l.stage - 24, small and 154 or 195), footer.h
    local x, y = (l.stage - w) / 2, footer.y
    if zoom.w > 0 then
        local left = (l.stage - w - zoom.w - 8) / 2
        if left >= 12 then
            x, zoom.x = left, left + w + 8
            zoom.cx = zoom.x + zoom.w / 2
        else
            w = math.min(w, l.stage * 0.58)
            x, y = (l.stage - w) / 2, y - h - 5
        end
    end
    l.previewBottom = y
    l.closure = {x = x, y = y, w = w, h = h, cx = x+w/2, cy = y+h/2, label = label}
end

-- Anchor to the permanent footer so the slots stay put when the inventory hides the zoom switch.
function Slots.layout(editor, l)
    local look = Pieces.view(editor.draft)
    local small = l.compact or l.small
    closure(editor, l, small)
    local pad, top = small and 8 or 24, small and 55 or 98
    local span = (l.back or l.zoom).y - top - (small and 16 or 28)
    local rows = math.ceil(#slots / 2)
    local step = math.min(100, span / rows)
    local size = math.floor(math.min(67, step - 8, l.stage * 0.145))
    local w = l.stage >= 685 and size >= 44 and math.min(224, l.stage * 0.238) or size
    local y = top + (span - rows * step) / 2
    l.gear = {}
    for i, slot in ipairs(slots) do
        local field, title = worn(look, slot)
        local x = i <= rows and pad or l.stage - pad - w
        local cy = y + ((i - 1) % rows + 0.5) * step
        l.gear[i] = {field = field, title = title, slot = slot, x = x, y = cy-size/2, cy = cy, w = w, h = size}
    end
    return l
end

-- Start each tab from the current outfit and commit only the active trial on confirmation.
local function browse(editor, slot, field)
    if editor.picker then editor:cancel() end
    if editor.sheet then
        editor.sheet:locate(field)
        editor.sheet:browse()
    else
        local entry = entries[field]
        editor:select(5, entry.section)
        editor:browse(entry.row)
    end
    if #slot <= 3 then return end
    local picker = editor.picker
    picker.related = {}
    for i = 3, #slot do
        local key = slot[i]
        picker.related[i-2] = {name = entries[key].name, select = function() browse(editor, slot, key) end}
        if key == field then picker.current = i-2 end
    end
end

local function close(r, x, y)
    local size = math.min(22, r.h * 0.4)
    return x >= r.x+r.w-size and y <= r.y+size
end

function Slots.click(editor, l, x, y, remove)
    if not l.gear then return end
    if not remove and l.closure and UI.hit(l.closure, x, y) then
        Closure.toggle(editor)
        return true
    end
    for _, r in ipairs(l.gear) do
        if UI.hit(r, x, y) then
            local field = r.field
            if r.title and (remove or close(r, x, y)) then
                local empty = Ownership.empty(field)
                if editor.sheet then editor.sheet:wear(empty, field)
                else editor:set(field, empty) end
            elseif not remove then
                browse(editor, r.slot, field)
            end
            return true
        end
    end
end

local mint, soft, ink = 0x91e2c6, 0x9ab4bb, 0x10232b

function Slots.draw(l, fonts)
    if not l.gear then return end
    if l.closure then
        UI.button(fonts.bold, l.closure, "V   " .. l.closure.label, false, l.small or l.compact)
    end
    local mx, my = input.position()
    local tip
    for _, r in ipairs(l.gear) do
        local x, y, w, h = r.x, r.y, r.w, r.h
        local hot = UI.hit(r, mx, my)
        local tint = r.title and mint or soft
        overlay.rect(x, y, w, h, 10, hot and 0xffc399 or r.title and 0xcd77c8b3 or 0x8759757d)
        overlay.rect(x+1.5, y+1.5, w-3, h-3, 9, hot and 0xfe304c52 or 0xfa152b33)
        Icons(r.field == "mascotHead" and r.field or r.slot[2], x + h * 0.46, r.cy, h * 0.55, tint)
        if w > h then
            local size = math.min(16, h*0.26)
            UI.label(fonts.bold, r.slot[1], x+h-4, r.cy-h*0.16, size, tint, w-h-16)
            UI.label(fonts.body, r.title or "Frei", x+h-4, r.cy+h*0.16, size-1, r.title and 0xfff9ee or soft, w-h-4)
        elseif hot then
            tip = r.slot[1] .. " · " .. (r.title or "Frei")
        end
        local pad = math.min(11, h*0.19)
        local cx, cy = x+w-pad, y+pad
        local color = hot and r.title and close(r, mx, my) and 0xffc399 or tint
        if r.title then
            overlay.line(cx-3, cy-3, cx+3, cy+3, 1.6, color)
            overlay.line(cx-3, cy+3, cx+3, cy-3, 1.6, color)
        else
            overlay.line(cx-3, cy, cx+3, cy, 1.6, color)
            overlay.line(cx, cy-3, cx, cy+3, 1.6, color)
        end
    end
    if tip then
        local width, cy = math.min(l.stage - 16, 280), (l.previewBottom or l.zoom.y) - 16
        overlay.rect((l.stage-width)/2, cy-12, width, 24, 6, ink)
        UI.label(fonts.bold, tip, l.stage/2, cy, 14, mint, width-12, "center")
    end
end

return Slots
