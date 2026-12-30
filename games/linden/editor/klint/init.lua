local Dressing = require("games.linden.editor.dressing")
local Style = require("games.linden.editor.style")
local Klint = {items = {}, labels = {[0] = "Eigene Kleidung"}, sections = {}}

-- Link raw saved cuts to their visible slot, including shoes, separated bottoms and foundation layers.
local slots = {}
for section, rows in ipairs(Style) do
    local field = rows[1][1]
    for id = 1, #rows[1][4] do
        local key, cut = Dressing.slot(field, id)
        slots[key] = slots[key] or {}
        slots[key][cut] = {field = field, id = id, view = rows.view, section = section}
    end
end

local function collect(name, file)
    local category = {name = name, groups = {}, ids = {}}
    Klint.sections[#Klint.sections + 1] = category
    local tags = {}
    for _, entry in ipairs(require("games.linden.editor.klint." .. file)) do
        local label, tag, fields = unpack(entry)
        local slot
        for key, value in pairs(fields) do
            if slots[key] then slot = assert(slots[key][value], key .. value) end
        end
        if not tags[tag] then
            tags[tag] = {name = tag, ids = {}}
            category.groups[#category.groups + 1] = tags[tag]
        end
        local ids, id = tags[tag].ids, #Klint.items + 1
        category.ids[#category.ids + 1] = id
        ids[#ids + 1], Klint.labels[id] = id, label
        Klint.items[id] = {slot = assert(slot, label), fields = fields, section = #Klint.sections}
    end
end

collect("Oberteile", "tops")
collect("Jacken", "outer")
collect("Hosen & Röcke", "bottoms")
collect("Kleider", "dresses")
collect("Schuhe", "shoes")
collect("Accessoires", "extras")
collect("Wäsche", "underwear")
collect("Bademode", "swim")
collect("Korsagen", "corsets")

-- Change only the selected garment and its finish. The ordinary picker still supports independent dyes.
function Klint.fit(look, id)
    if id == 0 then return look end
    local item = Klint.items[id]
    Dressing.set(look, item.slot.field, item.slot.id)
    for key, value in pairs(item.fields) do
        if not slots[key] then Dressing.set(look, key, value) end
    end
    return look
end

return Klint
