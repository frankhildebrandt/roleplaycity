local Costumes = require("games.linden.character.costumes")
local Dressing = require("games.linden.editor.dressing")
local Commission = require("games.linden.closet.commission")
local Kinds = require("games.linden.closet.kinds")
local Style = require("games.linden.editor.style")

-- The places on the figure from head to toe. Each one opens the listed style sections.
local Slots = {
    {name = "Kopf", icon = "hat", 23, 3, 27},
    {name = "Ohrringe", icon = "ears", 33},
    {name = "Hals", icon = "neck", 30},
    {name = "Jacke", icon = "jacket", 9, 19},
    {name = "Oberteil", icon = "top", 8, 1},
    {name = "Unterhemd", icon = "vest", 21},
    {name = "Wäsche oben", icon = "foundation", 12, 17},
    {name = "Hände", icon = "gloves", 5, 26},
    {name = "Armschmuck", icon = "wrist", 34},
    {name = "Ringe", icon = "rings", 6, 7},
    {name = "Brille", icon = "glasses", 24, 31},
    {name = "Maske", icon = "mask", 32},
    {name = "Einteiler", icon = "dress", 11, 16, 15},
    {name = "Gürtel & Harness", icon = "belt", 25, 35},
    {name = "Unterteil", icon = "trousers", 10, 22, 2},
    {name = "Überziehshorts", icon = "shorts", 20},
    {name = "Wäsche unten", icon = "briefs", 13, 28, 18},
    {name = "Strümpfe", icon = "hosiery", 14},
    {name = "Socken", icon = "socks", 29},
    {name = "Schuhe", icon = "shoes", 4},
}

local entries, bySection = {}, {}
for i, slot in ipairs(Slots) do
    slot.index = i
    for _, section in ipairs(slot) do
        bySection[section] = slot
        for row, entry in ipairs(Style[section]) do
            entries[entry[1]] = {
                section = section, row = row, view = entry.view or Style[section].view,
                garment = row == 1 or Style[section].pieces,
            }
        end
    end
end

function Slots.of(section)
    return bySection[section]
end

function Slots.entry(field)
    return entries[field]
end

-- Tell a whole piece from its dye, its pattern or a choice of the tailor.
function Slots.garment(field)
    return entries[field] ~= nil and entries[field].garment
end

-- A costume can bring its own animal head, so the head slot looks beyond the saved field.
function Slots.empty(look, field)
    if field == "mascotHead" then return not Costumes.head(look) end
    return Dressing.value(look, field) == Kinds.empty(field)
end

-- Colours and patterns belong to a cut. Rings and other single pieces stand on their own.
function Slots.visible(look, section)
    local rows = Style[section]
    local shown = {title = rows.title, view = rows.view, pieces = rows.pieces, reset = rows.reset, rows[1]}
    if not rows.pieces and Slots.empty(look, rows[1][1]) then return shown end
    for i = 2, #rows do
        if Dressing.available(look, rows[i][1]) then shown[#shown+1] = rows[i] end
    end
    return shown
end

function Slots.rows(look, section)
    return #Slots.visible(look, section)
end

function Slots.worn(look, slot)
    local worn = {}
    for _, section in ipairs(slot) do
        local rows = Style[section]
        for row = 1, rows.pieces and #rows or 1 do
            local field, labels = rows[row][1], rows[row][4]
            if not Slots.empty(look, field) then
                local title = labels[Dressing.value(look, field)]
                if field == "mascotHead" then title = Costumes.names[Costumes.head(look)] end
                worn[#worn + 1] = {field = field, title = title}
            end
        end
    end
    return worn
end

function Slots.summary(worn)
    if #worn > 1 then return #worn .. " angelegt" end
    return worn[1] and worn[1].title
end

-- Open the worn piece first. An empty slot starts with its largest selection.
function Slots.start(look, slot)
    local first = Slots.worn(look, slot)[1]
    if first then return entries[first.field].section, entries[first.field].row end
    return slot[1], 1
end

function Slots.next(section, by)
    return Slots[(bySection[section].index - 1 + by) % #Slots + 1]
end

-- Jewellery, glasses and masks come from shops only.
function Slots.sewn(slot)
    return Commission.sews(Kinds.byField[Dressing.slot(Style[slot[1]][1][1], 2)])
end

return Slots
