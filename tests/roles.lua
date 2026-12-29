local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Roles = require("games.linden.editor.roles")
local Ownership = require("games.linden.character.ownership")

-- Returning from a preview brings back even a custom, unsaved stack of clothes.
local function fitting(body)
    local start = Look.neutral()
    start.body, start.bust, start.chest, start.bra, start.briefs = body, 8.0625, 9, 25, 30
    start.costume, start.headwear, start.mascotHead, start.mask, start.socks = 5, 28, 2, 6, 8
    local original = Look.encode(start)
    local editor = Editor.new({name = "Mika", hidden = true})
    editor:prepare(original)
    Roles.move(editor, 1)
    assert(not editor.role and Look.encode(editor.draft) == original)
    editor.mode = "shop"
    editor:select(5)
    assert(#Roles == 19)
    local owned = Ownership.initial(original)
    local seen = {}
    for i, role in ipairs(Roles) do
        Roles.move(editor, 1)
        local draft = editor.draft
        local code = Look.encode(draft)
        assert(editor.role == i and editor.preview.zoom == 0 and not seen[code])
        seen[code] = true
        assert(Look.valid(code) and Look.encode(Look.decode(code)) == code)
        assert(Ownership.accept(owned, start, draft, false, true))
        assert(not Ownership.accept(owned, start, draft, false, false))
        local acquired = Ownership.add(owned, draft)
        assert(Ownership.valid(acquired) and Ownership.accept(acquired, start, draft, false, false))
        for key, value in pairs(role[2]) do assert(Ownership.slot(key) and draft[key] == value, key) end
        for _, key in ipairs({"bra", "briefs", "chest", "bust", "body"}) do assert(start[key] == draft[key], key) end
    end
    Roles.move(editor, 1)
    assert(not editor.role and Look.encode(editor.draft) == original)
    Roles.move(editor, -1)
    assert(editor.role == #Roles)
    editor:set("neck", 1)
    assert(not editor.role)
    local personal = Look.encode(editor.draft)
    Roles.move(editor, 1)
    editor.history:step(editor, true)
    assert(Look.encode(editor.draft) == personal and not editor.role)
    editor.history:step(editor, false)
    assert(editor.role == 1)
    Roles.move(editor, -1)
    assert(Look.encode(editor.draft) == personal)
    editor:cancel()
    assert(not editor.role and not editor.active and not editor.custom)
end

fitting(1)
fitting(2)
print("PASS roles | shop, preview, personal details, undo and wardrobe")
