local Editor = require("games.linden.editor")
local Commission = require("games.linden.closet.commission")
local Kinds = require("games.linden.closet.kinds")
local Look = require("games.linden.character.look")
local Roles = require("games.linden.editor.roles")
local Holdings = require("tests.holdings")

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
    editor.mode = "tailor"
    editor:select(5)
    assert(#Roles == 59 and #Roles.groups == 5)
    local owned = Holdings.initial(original)
    local seen = {}
    for i, role in ipairs(Roles) do
        Roles.move(editor, 1)
        local draft = editor.draft
        local code = Look.encode(draft)
        assert(editor.role == i and editor.preview.zoom == 0 and not seen[code])
        seen[code] = true
        assert(Look.valid(code) and Look.encode(Look.decode(code)) == code)
        assert(not Holdings.accept(owned, start, draft))
        local acquired = Holdings.add(owned, draft)
        assert(Holdings.valid(acquired) and Holdings.accept(acquired, start, draft))
        for key, value in pairs(role[2]) do
            local kind = Kinds.byField[key]
            assert(kind or Kinds.garment(key), key)
            assert(draft[key] == ((not kind or Commission.sews(kind)) and value or start[key]), key)
        end
        for _, key in ipairs({"bra", "briefs", "chest", "bust", "body"}) do assert(start[key] == draft[key], key) end
    end
    Roles.move(editor, 1)
    assert(not editor.role and Look.encode(editor.draft) == original)
    Roles.move(editor, -1)
    assert(editor.role == #Roles)
    local neckline = editor.draft.neck == 1 and 2 or 1
    editor:set("neck", neckline)
    assert(editor.draft.neck == neckline and not editor.role)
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

-- The role gallery previews on our own character. Cancelling leaves the selected outfit untouched.
local function gallery(body)
    local p = Look.neutral()
    p.body, p.bust, p.chest, p.briefs, p.coat, p.hair, p.top = body, 6.8125, 8.625, 27, 21, 12, 4
    local source = Look.encode(p)
    local editor = Editor.new({name = "Mika", hidden = true})
    editor:prepare(source)
    editor:gallery()
    assert(not editor.picker)
    editor.mode = "tailor"
    editor:select(5)
    editor.preview.zoom = 0.75
    editor:gallery()
    local picker = editor.picker
    assert(picker:chosen() == 0 and not picker.index and editor.preview.zoom == 0)
    local count = 0
    for i, group in ipairs(Roles.groups) do
        picker:filter(i)
        for j, id in ipairs(group.ids) do
            count = count + 1
            assert(id == count and Roles.labels[id] == Roles[id][1])
            picker:choose(j)
            assert(picker.index == j and picker:chosen() == id and picker.group == i)
            local fitted = Look.encode(Roles.fit(p, id))
            assert(Look.encode(picker.draft) == fitted and Look.encode(picker:trial(id, true)) == fitted)
            assert(Look.encode(editor.draft) == source)
        end
    end
    assert(count == #Roles)
    picker:reset()
    assert(picker:chosen() == 0 and not picker.index and Look.encode(picker.draft) == source)
    picker.history:step(picker, true)
    assert(picker:chosen() == count)
    picker.history:step(picker, false)
    assert(picker:chosen() == 0)
    editor:cancel()
    assert(not editor.picker and not editor.role and editor.preview.zoom == 0.75)
    Roles.move(editor, 3)
    editor:gallery()
    picker = editor.picker
    assert(picker:chosen() == 3 and picker.group == 1 and picker.index == 3)
    picker:filter(2)
    picker:choose(1)
    editor:save()
    assert(editor.active and not editor.picker and editor.role == Roles.groups[2].ids[1])
    editor.history:step(editor, true)
    assert(editor.role == 3)
    editor:gallery()
    editor.picker:reset()
    editor:save()
    assert(not editor.picker and not editor.role and Look.encode(editor.draft) == source)
    editor:cancel()
end

fitting(1)
fitting(2)
gallery(1)
gallery(2)
print("PASS roles | shop, preview, personal details, undo and wardrobe")
