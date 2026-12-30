local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Sheet = require("games.linden.editor.sheet")
local Slots = require("games.linden.editor.gear_slots")

local function resize(w, h)
    window.resize(w, h)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x10232b)
        window.finish()
    end
end

-- Exercise the shop and owned-only inventory through their real equipment buttons.
return function(renderer, fonts)
    local editor = Editor.new({name = "Mika", hidden = true}, fonts)
    local function image(name)
        editor:render(renderer, 0)
        assert(window.screenshot("build/masken-" .. name .. ".png"))
        window.finish()
    end
    local function button(remove)
        local layout = editor:layout()
        for _, slot in ipairs(layout.gear) do
            if slot.slot.name == "Maske" then
                assert(Slots.click(editor, layout, slot.x+4, slot.cy, remove))
                if not remove then
                    assert(editor.preview.view == "mask" and editor.picker.catalogue.view == "mask")
                    editor.picker:arrange("brands")
                end
                return
            end
        end
        error("Missing mask button")
    end
    local look = Look.neutral()
    look.body, look.profile, look.hair, look.skin, look.color = 2, 1, 51, 3, 5
    look.headwear, look.hatColor, look.eyewear, look.frameColor = 27, 38, 6, 3
    look.coat, look.coatColor, look.outfit, look.shirtColor = 95, 28, 4, 3
    local source = Look.encode(look)
    resize(1536, 960)
    editor:prepare(source)
    editor.mode = "shop"
    editor:select(5, 32)
    button()
    editor.picker:filter(2)
    editor.picker:choose(2)
    assert(editor.picker:chosen() == 10 and Look.encode(editor.draft) == source)
    image("anprobe")
    editor:cancel()
    assert(Look.encode(editor.draft) == source)
    button()
    editor.picker:filter(3)
    editor.picker:choose(4)
    editor:save()
    assert(editor.draft.mask == 16)
    button(true)
    assert(Look.encode(editor.draft) == source)
    button()
    editor.picker:filter(4)
    assert(editor.picker.groups[4].brand == "Nahtpause" and #editor.picker.ids == 2)
    editor.picker:choose(2)
    assert(editor.picker:chosen() == 18 and editor.picker.draft.mask == 18)
    image("betriebe")
    editor:save()
    assert(editor.draft.mask == 18)
    button(true)
    assert(Look.encode(editor.draft) == source)
    button()
    editor.picker:filter(5)
    assert(editor.picker.groups[5].brand == "Hainfalter" and #editor.picker.ids == 3)
    editor.picker:choose(1)
    assert(editor.picker.draft.mask == 19 and editor.picker.draft.headwear == 27)
    image("revier")
    editor:cancel()
    assert(Look.encode(editor.draft) == source)
    local owned
    for _, id in ipairs({5, 6, 8, 10, 13, 14, 15, 16, 17, 19, 20}) do
        look.mask = id
        owned = Ownership.add(owned, look)
    end
    editor.mode, editor.remember, editor.economy = "sheet", {}, true
    editor.profile = {name = "Mika", age = 31, owned = owned}
    editor.sheet = Sheet.new(editor)
    editor.sheet:locate("mask")
    button()
    editor.picker:filter(2)
    assert(#editor.picker.ids == 1 and editor.picker.ids[1] == 10)
    editor.picker:filter(3)
    editor.picker:choose(3)
    image("besitz")
    editor:save()
    assert(editor.draft.mask == 15)
    image("garderobe")
    button(true)
    assert(Look.encode(editor.draft) == source)
    editor.sheet:change()
    assert(editor.draft.mask == 15)
    editor.sheet:wear(12)
    assert(editor.draft.mask == 15 and editor.profile.owned == owned)
    resize(560, 420)
    button()
    editor.picker:filter(4)
    assert(#editor.picker.ids == 1 and editor.picker.ids[1] == 17)
    editor.picker:choose(1)
    assert(editor.picker.draft.mask == 17 and editor.draft.mask == 15)
    image("betriebe-klein")
    editor.picker:filter(5)
    assert(#editor.picker.ids == 2 and editor.picker.ids[2] == 20)
    editor.picker:choose(1)
    image("revier-klein")
    editor.picker:filter(1)
    editor.picker:choose(3)
    assert(editor.picker:chosen() == 8 and editor.draft.mask == 15)
    image("klein")
    editor.picker:reset()
    editor:save()
    assert(Look.encode(editor.draft) == source)
end
