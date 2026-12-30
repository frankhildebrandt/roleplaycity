local Dressing = require("games.linden.editor.dressing")
local Groups = require("games.linden.editor.garment_groups")
local Klint = require("games.linden.editor.klint")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")

-- Count new saved cuts, excluding colour, print and body variants.
local first = {top = 98, coat = 146, bottom = 97, skirt = 25, dress = 59, shoeCut = 193,
               headwear = 50, eyewear = 52, belt = 33, armwear = 41, bra = 28, briefs = 42,
               swim = 24, swimTop = 15, swimBottom = 24}
local expected = {100, 80, 100, 60, 64, 96, 150, 100, 25}
local seen, styles, counts = {}, {}, {}
for section, category in ipairs(Klint.sections) do
    local n = 0
    for _, group in ipairs(category.groups) do
        if section <= 6 then styles[group.name] = (styles[group.name] or 0) + #group.ids end
        for _, id in ipairs(group.ids) do
            assert(not seen[id] and Klint.items[id])
            seen[id], n = true, n + 1
        end
    end
    assert(n == expected[section], category.name)
end
for _, name in ipairs({"Business", "Abend", "Club", "Street", "Alltag", "Sport", "Arbeit", "Retro", "Sommer", "Avantgarde"}) do
    assert(styles[name] == 50, name)
end

local base = Look.neutral()
local owned = Ownership.initial(Look.encode(base))
for id, item in ipairs(Klint.items) do
    local slot = item.slot
    local field, cut = Dressing.slot(slot.field, slot.id)
    local key = field .. cut
    assert(seen[id] and first[field] and cut >= first[field] and item.fields[field] == cut, key)
    assert(not counts[key], key)
    counts[key] = true
    local matches = 0
    for _, group in ipairs(Groups[slot.field]) do
        for _, choice in ipairs(group.ids) do
            if choice == slot.id then matches = matches + 1 end
        end
    end
    assert(matches == 1, key .. " picker count " .. matches)
    assert(not Ownership.has(owned, field, cut), key)
    for body = 1, 2 do
        local look = Look.neutral()
        look.body = body
        Klint.fit(look, id)
        local code = Look.encode(look)
        local saved = Look.decode(code)
        assert(Look.valid(code) and Look.encode(saved) == code and saved.body == body, key)
        for k, v in pairs(item.fields) do assert(saved[k] == v, key .. " " .. k) end
        assert(Dressing.value(saved, slot.field) == slot.id, key)
        if body == 1 then owned = Ownership.add(owned, saved) end
        assert(Ownership.has(owned, field, cut), key)
    end
end
assert(#Klint.items == 775 and Ownership.valid(owned))
for field, start in pairs(first) do
    for cut = start, Look.limits[field] do assert(counts[field .. cut], field .. cut) end
end

-- Keep the page boundary and the precision of the torso sliders when outfits are layered.
for _, coat in ipairs({1, 128, 129, 192, 193, 225}) do
    local look = Look.neutral()
    for key, value in pairs(Look.limits) do look[key] = value end
    look.coat, look.bust = coat, 8.0625
    local code = Look.encode(look)
    local saved = Look.decode(code)
    assert(#code <= 136 and Look.valid(code) and Look.encode(saved) == code)
    for k, v in pairs(look) do assert(saved[k] == v, k) end
end
print("PASS Klint | 775 new cuts, both bodies, ten styles, wardrobe, ownership and saved profiles")
