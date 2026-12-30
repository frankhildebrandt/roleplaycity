local Collection = require("games.linden.character.collection")
local Details = require("games.linden.character.details")
local Dressing = require("games.linden.editor.dressing")
local Groups = require("games.linden.editor.garment_groups")
local Face = require("games.linden.character.face")
local Finishes = require("games.linden.editor.finishes")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Style = require("games.linden.editor.style")

-- Count new saved cuts, excluding colour, print and body variants.
local first = {top = 98, coat = 146, bottom = 97, skirt = 25, dress = 59, shoeCut = 193,
               headwear = 50, eyewear = 52, belt = 33, armwear = 41, bra = 28, briefs = 42,
               swim = 24, swimTop = 15, swimBottom = 24}
-- The streetwear that followed starts right behind this collection.
local last = {top = 222, coat = 225, bottom = 172, skirt = 48, dress = 118, shoeCut = 256, headwear = 73, bra = 102, briefs = 116}
local expected = {tops = 100, outer = 80, bottoms = 100, dresses = 60, shoes = 64, extras = 96,
                  underwear = 150, swim = 100, corsets = 25}
local everyday = {tops = true, outer = true, bottoms = true, dresses = true, shoes = true, extras = true}

-- Each saved cut belongs to one visible picker entry, whatever its label or grouping.
local places = {}
for _, section in ipairs(Style) do
    local field = section[1][1]
    for id = 1, #section[1][4] do
        local slot, cut = Dressing.slot(field, id)
        places[slot .. cut] = {field = field, id = id}
    end
end

local function matches(groups, id)
    local count, name = 0, nil
    for _, group in ipairs(groups) do
        for _, choice in ipairs(group.ids) do
            if choice == id then count, name = count + 1, group.name end
        end
    end
    return count, name
end

local owned = Holdings.initial(Look.encode(Look.neutral()))
local counts, styles, total = {}, {}, 0

local function fit(name, occasion, fields)
    local slot
    for field in pairs(fields) do
        if first[field] then slot = field end
    end
    local cut = fields[slot]
    local key = slot .. cut
    assert(cut >= first[slot] and not counts[key], key)
    counts[key], total = true, total + 1
    local place = places[key]
    local field, id = place.field, place.id
    assert(matches(Groups[field], id) == 1, key .. " cut")
    local count, group = matches(Groups.occasions[field], id)
    assert(count == 1 and group == occasion and Finishes.occasion(field, id) == occasion, key .. " occasion")
    assert(not Holdings.has(owned, slot, cut), key)
    for body = 1, 2 do
        local look = Look.neutral()
        look.body = body
        Dressing.set(look, field, id)
        Finishes.apply(look, field, id)
        local code = Look.encode(look)
        local saved = Look.decode(code)
        assert(Look.valid(code) and Look.encode(saved) == code and saved.body == body, key)
        for part, value in pairs(fields) do assert(saved[part] == value, key .. " " .. part) end
        assert(Dressing.value(saved, field) == id, key)
        if body == 1 then owned = Holdings.add(owned, saved) end
        assert(Holdings.has(owned, slot, cut), key)
    end
end

for file, amount in pairs(expected) do
    local items = require("games.linden.character.klint." .. file)
    assert(#items == amount, file)
    for _, item in ipairs(items) do
        fit(unpack(item))
        if everyday[file] then styles[item[2]] = (styles[item[2]] or 0) + 1 end
    end
end
for _, name in ipairs({"Business", "Abend", "Club", "Street", "Alltag", "Sport", "Arbeit", "Retro", "Sommer", "Avantgarde"}) do
    assert(styles[name] == 50, name)
end
assert(total == 775 and Holdings.valid(owned))
for field, from in pairs(first) do
    for cut = from, last[field] or Look.limits[field] do assert(counts[field .. cut], field .. cut) end
end

-- Both underbust categories remain selectable and retain their individual finishes after a save.
for slot, range in pairs({top = {250, 269}, bra = {388, 400}}) do
    local cuts = require("games.linden.character.corvane").cuts[slot]
    for id = range[1], range[2] do
        local row = cuts[id]
        local cut, name, category, occasion = unpack(row)
        local place = places[slot .. cut]
        local _, label = matches(Groups[place.field], place.id)
        local count, collection = matches(Groups.collections[place.field], place.id)
        assert(label == "Underboob" and label == category, name)
        assert(count == 1 and collection == category, name)
        fit(name, occasion, {[slot] = cut, [slot .. "Color"] = row.color, [slot .. "Print"] = row.print})
    end
end

-- Keep the page boundary and the precision of the torso sliders when outfits are layered.
-- A cut beyond the published page may use the full profile length, older ones must stay compact.
local compact = {shoeCut = 256, neck = 16, briefs = 128, bra = 128, dress = 128, top = 256, bottom = 192, bustGap = 3, hairDye = 1}
for _, key in ipairs(Collection.fits) do compact[key] = 1 end
for _, key in ipairs(Collection.trims) do compact[key] = 1 end
for _, key in ipairs(Collection.alterations) do compact[key] = 1 end
for _, key in ipairs(Collection.layers) do compact[key] = 1 end
for _, key in ipairs(require("games.linden.character.body_hair").fields) do compact[key] = 1 end
for _, key in ipairs(Face.fields) do compact[key] = Face.neutral[key] end
for _, key in ipairs({"hairDye", "tipDye", "beardDye", "browDye", "eyeStyle"}) do compact[key] = 1 end
for _, field in ipairs(require("games.linden.character.cosmetics").fields) do compact[field[1]] = 1 end
for key, size in pairs({lipstick = 8, eyeshadow = 8, blush = 4, eyeliner = 4, lashes = 4}) do compact[key] = size end
local function layered(coat, limits, longest)
    local look = Look.neutral()
    for key, value in pairs(Look.limits) do look[key] = math.min(limits[key] or value, value) end
    look.coat, look.bust = coat, 8.0625
    local code = Look.encode(look)
    local saved = Look.decode(code)
    assert(#code <= longest and Look.valid(code) and Look.encode(saved) == code)
    for k, v in pairs(look) do assert(saved[k] == v, k) end
end
for _, coat in ipairs({1, 128, 129, 192, 193, 225}) do
    layered(coat, compact, 136)
    layered(coat, {}, Details.longest)
end
print("PASS Klint | 775 new cuts, both bodies, ten occasions, wardrobe, ownership and saved profiles")
