local Catalog = require("games.linden.tattoos.catalog")
local Inbox = require("games.linden.social.inbox")
local Layer = require("games.linden.tattoos.layer")
local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Studio = require("games.linden.tattoos.editor")
local ready = require("tests.ink_ready")

-- Wrap in the same column even when the last catalogue row has just two buttons.
local function arrows(studio)
    local original, active = input
    input = {
        pressed = function(k) return k == active end,
        position = function() return 0, 0 end,
        clicked = function() return false end,
        wheel = function() return 0 end,
    }
    studio:browse()
    studio.catalogue, active = 1, key.left
    studio:control()
    assert(studio.catalogue == 38)
    active = key.right
    studio:control()
    assert(studio.catalogue == 1)
    for column, last in ipairs({37, 38, 35, 36}) do
        studio.catalogue, active = column, key.up
        studio:control()
        assert(studio.catalogue == last)
        active = key.down
        studio:control()
        assert(studio.catalogue == column)
    end
    studio:browse()
    studio:edit("motif", 320)
    active = key.right
    studio:control()
    assert(studio.design.motif == 1 and studio.page == 1)
    active = key.left
    studio:control()
    assert(studio.design.motif == 320 and studio.page == 38)
    input = original
    studio:edit("motif", 1)
end

-- Select a two-by-two page through the same buttons used in both studios.
local function selectTile(studio, id)
    local page = Catalog.pages[id]
    Mouse.press(studio, studio:layout().browse)
    Mouse.press(studio, studio:layout().groups[page])
    assert(studio.page == page and not studio.catalogue and not studio.layer)
    local tiles = studio:layout().tiles
    assert(#tiles == 4)
    Mouse.press(studio, tiles[(id-1)%4+1])
    assert(studio.design.motif == id and studio.design.size == Catalog.sizes[id])
    assert(not studio:layout().wrap)
end

-- Keep the anchor fixed for the strength comparison, then move, rotate and replay the design.
local function adjust(studio, render)
    local original, previous = studio.layer, studio.history[#studio.history]
    local panel = studio:layout()
    for percent = 5, 100, 5 do
        Mouse.press(studio, panel.controls[5], (percent-5)/95)
        assert(studio.design.strength == percent)
        if percent == 5 or percent == 50 then render("strength-" .. percent) end
    end
    assert(studio.layer == original)
    Mouse.press(studio, panel.controls[1], 0)
    assert(studio.design.size == 12)
    Mouse.press(studio, panel.controls[1], 1)
    assert(studio.design.size == 1000)
    Mouse.press(studio, panel.controls[1], (94-12)/988)
    Mouse.press(studio, panel.controls[2], 1)
    assert(studio.design.angle == 359)
    Mouse.press(studio, panel.controls[2], 37/359)
    Mouse.press(studio, panel.colors[10])
    Mouse.click(studio, 362, 418)
    assert(studio.design.size == 94 and studio.design.angle == 37 and studio.design.dye == 10)
    render("adjusted")
    local inbox = Inbox.new()
    local sum = Layer.check(Layer.initial, studio.layer)
    inbox:receive(("inkp 1 1 0 1 %08x  %s"):format(sum, studio.layer))
    studio.editor.preview.player.ink = ready(inbox, 1)
    render("loaded")
    while #studio.history > 0 and studio.history[#studio.history] ~= previous do studio:undo() end
    assert(studio.layer == original)
end

return function(editor, capture, body, book)
    local function render(tag) capture(book.key .. "-" .. tag) end
    local original, saved = editor.studio, editor.draft
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, body == 1 and 2 or 5, 9
    look.outfit, look.trousers, look.shoes = 8, 8, 4
    look.bra, look.briefs, look.socks = 4, 5, 4
    editor.draft = look
    local studio = Studio.new(editor, body, {base="", count=0})
    editor.studio, editor.preview.player.ink = studio, studio.original
    window.resize(560,420)
    arrows(studio)
    selectTile(studio, book.first+11)
    render("compact")
    window.resize(1200,790)
    studio:wear(true)
    for i, region in ipairs(book.regions) do
        local id = book.first+i-1
        studio:edit("remove")
        studio:focus(region)
        editor.preview.panX = book.pan[region] or 0
        selectTile(studio, id)
        if region >= 16 and region <= 18 then
            render("outfit-bare-" .. id)
            studio:wear(false)
        end
        render("bare-" .. id)
        Mouse.click(studio, 360, 395)
        assert(not studio.covered and Layer.valid(studio.layer, body), id)
        render(id)
        if book.inspect then book.inspect(studio, render, id) end
        if not studio.outfit then
            studio:wear(true)
            render("outfit-" .. id)
        end
        if id == book.adjust then adjust(studio, render) end
    end
    editor.studio, editor.draft = original, saved
    editor.preview.player.ink = original.original
    original:focus(11)
    print("PASS", book.key, "| 12 studio placements, controls, undo and replay on body", body)
end
