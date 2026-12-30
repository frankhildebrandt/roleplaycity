local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Piece = require("games.linden.closet.piece")
local Places = require("games.linden.editor.slots")
local Slots = require("games.linden.editor.gear_slots")

local function resize(w, h)
    window.resize(w, h)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x10232b)
        window.finish()
    end
end

-- Exercise the tailor and the closet through the real equipment buttons.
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
    editor.mode = "tailor"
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
    -- The closet shows the same masks as finished pieces and nothing the player does not own.
    local owned = Holdings.initial(source)
    for _, id in ipairs({5, 8, 10, 13, 15, 17, 20}) do
        look.mask = id
        owned = Holdings.add(owned, look)
    end
    editor.profile, editor.economy, editor.closet = {name = "Mika", age = 31, code = source}, {}, owned
    editor:open({x = 0, z = 0, state = {look = source}}, true)
    local rack = editor.rack
    local function wear(id)
        for _, item in ipairs(rack.items) do
            local _, fields = Piece.decode(item.content)
            if fields.mask == id then return rack:toggle(item) end
        end
        error("Missing mask " .. id)
    end
    for _, slot in ipairs(Places) do
        if slot.name == "Maske" then editor:visit(slot) end
    end
    editor:layout()
    assert(#rack.items == 7)
    wear(15)
    assert(editor.draft.mask == 15 and editor.preview.view == "mask")
    image("besitz")
    wear(15)
    assert(Look.encode(editor.draft) == source)
    resize(560, 420)
    wear(17)
    image("betriebe-klein")
    wear(20)
    assert(editor.draft.mask == 20 and editor.closet == owned)
    image("revier-klein")
end
