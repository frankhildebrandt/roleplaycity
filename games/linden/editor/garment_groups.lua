local Collections = require("games.linden.editor.garment_collections")
local Corvane = require("games.linden.character.corvane")
local Dressing = require("games.linden.editor.dressing")
local Eyewear = require("games.linden.character.accessories.eyewear")
local Finishes = require("games.linden.editor.finishes")
local Harness = require("games.linden.character.harness")
local Occasions = require("games.linden.editor.occasions")

local function group(name, ids, brand)
    return {name = name, ids = ids or {}, brand = brand}
end

-- "Kurz 2 5-7" lists a whole category, one cut and a range of cuts.
local function each(list, visit)
    for word in list:gmatch("%S+") do
        local first, last = word:match("^(%d+)%-?(%d*)$")
        if first then
            for cut = tonumber(first), tonumber(last) or tonumber(first) do visit(cut) end
        else
            visit(word)
        end
    end
end

-- Each frame maker works in one shape. Clear and tinted lenses keep their own row.
local function frames()
    local shapes = {"schmal", "kräftig", "sportlich", "ausgefallen"}
    local makers = {kaimetrik = 1, bogenkoje = 2, flutlauf = 3, faltlicht = 4}
    local rows = {}
    for _, lens in ipairs({"Klar", "Sonne"}) do
        for _, shape in ipairs(shapes) do rows[#rows+1] = group(lens .. "·" .. shape) end
    end
    for cut = 1, #Eyewear.names do
        local row = (Eyewear.clear(cut) and 0 or 4) + (makers[Eyewear.brand[cut]] or 1)
        table.insert(rows[row].ids, cut)
    end
    return rows
end

local groups = {eyewear = frames()}
for _, file in ipairs({"upper", "lower", "shoes", "underwear", "accessories"}) do
    for field, rows in pairs(require("games.linden.editor.cuts." .. file)) do
        groups[field] = {}
        for i, row in ipairs(rows) do
            local ids = {}
            each(row[2], function(cut) ids[#ids+1] = cut end)
            groups[field][i] = group(row[1], ids)
        end
    end
end
groups.wristR = groups.wristL

-- Corvane names the category of every cut. A category of its own follows the published ones.
local fields = {bra = "foundation", bottom = "trouserCut"}
for slot, cuts in pairs(Corvane.cuts) do
    local rows, byName, order = groups[fields[slot] or slot], {}, {}
    for _, row in ipairs(rows) do byName[row.name] = row end
    for cut in pairs(cuts) do order[#order+1] = cut end
    table.sort(order)
    for _, cut in ipairs(order) do
        local name = cuts[cut].category
        if not byName[name] then
            byName[name] = group(name)
            rows[#rows+1] = byName[name]
        end
        table.insert(byName[name].ids, cut)
    end
end

groups.harness = {group("Ohne", {1})}
for _, name in ipairs({"Harness", "Mieder", "Schulter", "Halsband", "Kette"}) do
    local row = group(name)
    for cut = 2, #Harness.names do
        if Harness.cuts[cut][2] == name then row.ids[#row.ids+1] = cut end
    end
    if #row.ids > 0 then table.insert(groups.harness, row) end
end

for _, key in ipairs(require("games.linden.character.details").jewellery) do
    if key:sub(1, 4) == "ring" then groups[key] = groups.ringL1 end
end

-- Translate storage cuts once. The original shoes and bare feet share shoeCut 1.
local function project(field, labels, rows, lines)
    local byCut, classic = {}, group("Klassisch")
    for id = 1, #labels do
        local slot, cut = Dressing.slot(field, id)
        if slot == "shoes" then classic.ids[#classic.ids + 1] = id else byCut[cut] = id end
    end
    local function convert(list)
        local result = {}
        for i, line in ipairs(list) do
            result[i] = group(line.name, {}, line.brand)
            for j, cut in ipairs(line.ids) do result[i].ids[j] = assert(byCut[cut], field .. cut) end
        end
        return result
    end
    local categories = convert(rows)
    if #classic.ids > 0 then table.insert(categories, 1, classic) end
    return categories, lines and convert(lines)
end

local pickers = {
    trouserCut = Dressing.bottoms, foundation = Dressing.bras, suit = Dressing.suits,
    stockingLength = Dressing.lengths, shoePair = Dressing.pairs,
}

-- Every arrangement covers exactly the same choices, so nothing disappears behind a filter.
local function rest(rows, name, result)
    local assigned, missing = {}, group(name)
    for _, row in ipairs(result) do
        for _, id in ipairs(row.ids) do assigned[id] = true end
    end
    for _, row in ipairs(rows) do
        for _, id in ipairs(row.ids) do
            if not assigned[id] then missing.ids[#missing.ids + 1] = id end
        end
    end
    if #missing.ids > 0 then result[#result + 1] = missing end
    return result
end

-- A design names its own occasion. Older cuts take it from the hand-sorted list or their category.
local function occasions(field, rows)
    local byName, byCut, known = {}, {}, Occasions[field]
    for name, list in pairs(known) do
        each(list, function(key)
            if type(key) == "number" then byCut[key] = name else byName[key] = name end
        end)
    end
    local named, result = {}, {}
    for _, row in ipairs(rows) do
        for _, id in ipairs(row.ids) do
            local slot, cut = Dressing.slot(field, id)
            local name = Finishes.occasion(field, id) or slot ~= "shoes" and (byCut[cut] or byName[row.name])
            if name and cut > 1 then
                named[name] = named[name] or group(name)
                table.insert(named[name].ids, id)
            end
        end
    end
    for _, name in ipairs(Occasions.orders[field] or Occasions.order) do result[#result + 1] = named[name] end
    return rest(rows, "Weitere", result)
end

groups.occasions, groups.collections, groups.brands = {}, {}, {}
for field, rows in pairs(groups) do
    if rows[1] then
        local lines = Collections[field]
        if pickers[field] then
            rows, lines = project(field, pickers[field], rows, lines)
            groups[field] = rows
        end
        groups.brands[field] = {}
        for _, line in ipairs(lines or {}) do
            for _, id in ipairs(line.ids) do groups.brands[field][id] = line.brand end
        end
        if lines then groups.collections[field] = rest(rows, "Ohne Marke", {unpack(lines)}) end
        if Occasions[field] then groups.occasions[field] = occasions(field, rows) end
    end
end

return groups
