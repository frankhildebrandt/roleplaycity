local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Preview = require("games.linden.editor.preview")
local Sheet = require("games.linden.editor.sheet")

-- Manual layers change only the displayed code, including for layered legacy jackets.
local function layers(body)
    local look = Look.neutral()
    look.body, look.coat, look.coatClosure, look.top = body, 54, 2, 4
    look.bra, look.briefs, look.vest, look.trousers = 5, 6, 3, 8
    look.bottom, look.socks, look.shoeCut, look.shoes = 5, 4, 257, 4
    look.stockings, look.stockingsColor, look.stockingsPrint = 36, 3, 1
    local saved = Look.encode(look)
    local preview = Preview.new()
    preview:frame("hosiery", look)
    local automatic = preview:selection(look)
    assert(not preview:layerActive() and preview:layerName() == "Automatisch")
    assert(automatic ~= saved and preview.notice)
    assert(preview:layer(1) == "Ganzes Outfit" and preview:layerActive())
    assert(preview:selection(look) == saved and not preview.notice)
    assert(preview:layer(1) == "Ohne Jacke")
    local open = Look.decode(preview:selection(look))
    assert(open.coat == 1 and open.jacket == 1 and open.coatClosure == 1)
    assert(open.shoeCut == 257 and open.top == 4 and open.bottom == 5)
    local classic = Look.neutral()
    classic.outfit = 2
    local inside = Look.decode(preview:selection(classic))
    assert(inside.outfit == 8 and inside.jacket == 1 and classic.outfit == 2)
    assert(preview:layer(1) == "Unterwäsche")
    local base = Look.decode(preview:selection(look))
    assert(base.coat == 1 and base.top == 1 and base.bottom == 1 and base.trousers == 8)
    assert(base.bra == 5 and base.vest == 3 and base.briefs == 6 and base.stockings == 36)
    assert(base.shoes == 4 and base.shoeCut == 1 and base.stockingsColor == 3)
    assert(preview:selection(look, false, false, false) == automatic)
    assert(preview:selection(look, false, true) == saved)
    preview.region = {}
    assert(preview:selection(look) == saved)
    preview.region = nil
    assert(preview:layer(1) == "Automatisch" and preview:selection(look) == automatic)
    assert(preview:layer(-1) == "Unterwäsche")
    preview:reset()
    assert(preview.zoom == 0 and preview.player.yaw == 0.16 and not preview.notice)
    assert(preview:layerActive() and Look.encode(look) == saved)
end

-- Both exits restore the user's framing, even after a role, angle or zoom change.
local function catalogue()
    local editor = Editor.new({name = "Mika", hidden = true})
    local code = Look.encode(Look.neutral())
    editor:prepare(code)
    editor.mode = "shop"
    editor:select(5, 8)
    local function compare(open)
        local preview, view = editor.preview, editor.preview.view
        for _, save in ipairs({false, true}) do
            preview.zoom, preview.player.yaw = 0.34, 1.13
            open()
            editor.picker:choose(2)
            preview:angle(3)
            if save then editor:save() else editor:cancel() end
            assert(not editor.picker and preview.view == view)
            assert(preview.zoom == 0.34 and preview.player.yaw == 1.13)
        end
    end
    compare(function() editor:browse(1) end)
    assert(editor.draft.top == 20)
    compare(function() editor:gallery() end)
    assert(editor.role == 2)
    editor:prepare(code)
    local pairs = Look.neutral()
    pairs.socks = 2
    local owned = Ownership.add(Ownership.initial(code), pairs)
    editor.profile, editor.remember = {owned = owned}, {}
    editor.sheet = Sheet.new(editor)
    editor.sheet:locate("socks")
    editor.preview:frame("jacket", editor.draft)
    compare(function()
        editor:browse(editor.row)
        assert(editor.preview.view == "socks" and editor.preview.zoom == 1)
    end)
    assert(editor.profile.owned == owned)
end

layers(1)
layers(2)
catalogue()
