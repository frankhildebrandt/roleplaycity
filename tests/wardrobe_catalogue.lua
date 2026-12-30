local Dressing = require("games.linden.editor.dressing")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")

-- Each visible choice must survive the wire and stay locked until its piece was granted.
return function()
    local plain, count = Look.neutral(), 0
    local start = Holdings.add({}, plain)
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
                local slot = Dressing.slot(field, id)
                assert(offered[id] and Kinds.garment(slot), field)
                local draft = Look.neutral()
                Dressing.set(draft, field, id)
                local decoded = Look.decode(Look.encode(draft))
                assert(Dressing.value(decoded, field) == id, field .. id)
                local granted = Holdings.add(start, decoded)
                assert(Holdings.valid(granted) and #granted >= #start, field .. id)
                assert(Holdings.accept(granted, plain, decoded))
                assert(Holdings.accept(start, plain, decoded) == (#granted == #start), field .. id)
                count = count + 1
            end
        end
    end
    return count
end
