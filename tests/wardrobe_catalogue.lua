local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

-- Each visible choice must survive the wire and only appear in the inventory after it was granted.
return function()
    local plain, count = Look.neutral(), 0
    local start = Ownership.add(nil, plain)
    for _, section in ipairs(Style) do
        for _, row in ipairs(section) do
            local field, offered = row[1], {}
            local picker = Picker.new(plain, row, section.view)
            for _, group in ipairs(picker.groups) do
                for _, id in ipairs(group.ids) do
                    assert(not offered[id], field)
                    offered[id] = true
                end
            end
            for id = 1, #row[4] do
                local slot, value = Dressing.slot(field, id)
                assert(offered[id] and Ownership.slot(slot), field)
                assert(not Ownership.has(start, slot, 0) and not Ownership.has(start, slot, Look.limits[slot] + 1))
                local draft = Look.neutral()
                Dressing.set(draft, field, id)
                local decoded = Look.decode(Look.encode(draft))
                assert(Dressing.value(decoded, field) == id, field .. id)
                local granted = Ownership.add(start, decoded)
                assert(Ownership.valid(granted) and Ownership.has(granted, slot, value), field .. id)
                assert(Ownership.accept(granted, plain, decoded, false, false))
                assert(Ownership.accept(start, plain, decoded, false, false) == Ownership.has(start, slot, value), field .. id)
                local filtered = Picker.new(decoded, row, section.view, granted)
                assert(filtered.index and filtered.ids[filtered.index] == id, field .. id)
                for _, group in ipairs(filtered.groups) do
                    for _, shown in ipairs(group.ids) do
                        assert(shown == id or Ownership.has(start, Dressing.slot(field, shown)), field .. shown)
                    end
                end
                count = count + 1
            end
        end
    end
    return count
end
