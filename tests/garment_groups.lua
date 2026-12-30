local Dressing = require("games.linden.editor.dressing")
local Groups = require("games.linden.editor.garment_groups")
local Look = require("games.linden.character.look")
local Occasions = require("games.linden.editor.occasions")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

-- Every view must contain each offered article exactly once, including classic composite fields.
local function index(row, groups)
    local field, seen, byCut = row[1], {}, {}
    for _, group in ipairs(groups) do
        assert(group.name ~= "" and #group.ids > 0, field)
        for _, id in ipairs(group.ids) do
            assert(row[4][id] and not seen[id], field .. id)
            seen[id] = true
            local slot, cut = Dressing.slot(field, id)
            if slot ~= "shoes" then byCut[cut] = group.name end
            if group.brand then assert(Groups.brands[field][id] == group.brand, field .. id) end
        end
    end
    for id = 1, #row[4] do assert(seen[id], field .. id) end
    return byCut
end

-- Filtering keeps the selected item, its undo history and the inventory restriction.
local function compare(row, view)
    local field, look = row[1], Look.neutral()
    local last = #row[4]
    Dressing.set(look, field, last)
    local source = Look.encode(look)
    local picker = Picker.new(look, row, view)
    local cuts = index(row, picker.groups)
    if #picker.arrangements == 0 then return cuts end
    for _, kind in ipairs(picker.arrangements) do
        picker:arrange(kind.key)
        assert(picker.arrangement == kind.key and picker:chosen() == last and picker.ids[picker.index] == last)
        index(row, picker.groups)
    end
    picker:reset()
    picker:arrange("cuts")
    picker.history:step(picker, true)
    assert(picker:chosen() == last and Look.encode(look) == source)
    local owned = Ownership.initial(source)
    picker = Picker.new(look, row, view, owned)
    for _, kind in ipairs(picker.arrangements) do
        picker:arrange(kind.key)
        assert(picker.ids[picker.index] == last)
        for _, group in ipairs(picker.groups) do
            for _, id in ipairs(group.ids) do assert(Ownership.has(owned, Dressing.slot(field, id))) end
        end
    end
    return cuts
end

local categories = {}
for _, section in ipairs(Style) do
    for _, row in ipairs(section) do
        if Groups[row[1]] then categories[row[1]] = compare(row, section.view) end
    end
end

-- A category stays short enough to leaf through. No catalogue ends in a brand of its own.
for field, rows in pairs(Groups) do
    for _, group in ipairs(rows) do
        assert(#group.ids <= 40, field .. " " .. group.name .. " " .. #group.ids)
        assert(not group.name:find("Klint"), field)
    end
end

-- The occasions keep their canonical order and only the unsorted rest follows them.
local position = {}
for i, name in ipairs(Occasions.order) do position[name] = i end
for field, rows in pairs(Groups.occasions) do
    if not Occasions.orders[field] then
        local previous = 0
        for i, group in ipairs(rows) do
            local at = assert(position[group.name] or i == #rows and math.huge, field .. " " .. group.name)
            assert(at > previous, field .. " " .. group.name)
            previous = at
        end
    end
end

local function belongs(field, cuts)
    for cut, name in pairs(cuts) do
        assert(categories[field][cut] == name, ("%s %d: %s"):format(field, cut, tostring(categories[field][cut])))
    end
end

belongs("top", {[12] = "Hemden", [55] = "Pullis", [98] = "Korsagen", [103] = "Korsagen", [223] = "Tops", [228] = "Blusen"})
belongs("coat", {[4] = "Hoodies", [50] = "Mäntel", [115] = "Dienst", [146] = "Blazer"})
belongs("shoePair", {[6] = "Sneaker", [29] = "High Heels", [148] = "Overknees", [193] = "Halbschuhe", [257] = "Plateaus"})
belongs("trouserCut", {[25] = "Jeans", [97] = "Anzughosen", [173] = "Shorts"})
belongs("stockingLength", {[23] = "Strumpfhosen", [36] = "Overknees", [37] = "Overknees"})
belongs("headwear", {[50] = "Hüte", [53] = "Kopfschmuck", [74] = "Helme"})
belongs("dress", {[26] = "Brautkleider", [59] = "Etui & Hemd", [119] = "Strick & Shirt"})
belongs("skirt", {[25] = "Kurz", [49] = "Faltenröcke"})
