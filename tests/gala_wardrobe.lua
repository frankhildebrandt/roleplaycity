local Catalog = require("games.linden.editor.catalog")
local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")
local Preview = require("games.linden.editor.preview")

-- This one-sided, fingerless Portier with classic gloves was saved before adding the gala cuts.
local code = "d002070VVVVVVOOOOOJ0800000000-0000S00000000000000000000000000000Gc0000000000000000000000000000000000000000000r_qB"
local previous = Look.decode(code)
local owned = Holdings.initial(code)
assert(Holdings.valid(owned))
assert(previous.armwear == 22 and previous.armEnd == 2 and Look.encode(previous) == code)

local function gallery(look)
    local rows = Catalog.rows(5, 26)
    local picker = Picker.new(look, rows[1], rows.view)
    for i, group in ipairs(picker.groups) do
        if group.name == "Abendmode" then
            picker:filter(i)
            return picker
        end
    end
end

-- Reopening a saved glove must preserve an explicit finish. Selecting another pair closes it.
local function fitting(body, cut)
    local original = Look.decode(code)
    original.body, original.dress = body, body == 1 and 9 or 29
    local shop = assert(gallery(original))
    assert(#shop.ids == 9)
    shop:choose(cut - 22)
    local trial = shop.draft
    assert(trial.armwear == cut and trial.armEnd == 3 and trial.armSide == 2)
    assert(trial.dress == original.dress and trial.gloves == 3 and trial.armPrint == 117 and trial.armColor == 128)
    assert(not Holdings.accept(owned, original, trial))
    shop.history:step(shop, true)
    assert(Look.encode(shop.draft) == Look.encode(original))
    shop.history:step(shop, false)
    assert(Look.encode(shop.draft) == Look.encode(trial))
    for hand = 1, 3 do
        Dressing.set(trial, "armEnd", hand)
        local saved = Look.decode(Look.encode(trial))
        local items = Holdings.add(owned, saved)
        local closet = assert(gallery(saved))
        assert(closet:chosen() == cut and closet.draft.armEnd == hand)
        assert(Holdings.valid(items))
        assert(Holdings.accept(items, original, saved))
    end
end

-- A short or single-sided glove can remain visible next to an asymmetric gown.
local function closeup(cut, dress, side, visible)
    local look = Look.neutral()
    look.dress, look.armSide = dress, side
    Dressing.set(look, "armwear", cut)
    local code = Look.encode(look)
    local preview = setmetatable({view = "arms", zoom = 1}, Preview)
    local near = Look.decode(preview:selection(look))
    assert(near.dress == (visible and dress or 1) and near.armEnd == 3 and near.armwear == cut)
    assert((not preview.notice) == visible and Look.encode(look) == code)
    preview.zoom = 0
    assert(preview:selection(look) == code and not preview.notice)
end

for body = 1, 2 do
    for cut = 23, 31 do fitting(body, cut) end
end
for cut = 23, 31 do
    closeup(cut, 30, 1, true)
    closeup(cut, 28, 1, false)
    closeup(cut, 29, 2, true)
    closeup(cut, 29, 3, (cut - 23) % 3 == 0)
end
