local Catalog = require("games.linden.tattoos.catalog")
local Inbox = require("games.linden.social.inbox")
local Layer = require("games.linden.tattoos.layer")
local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Studio = require("games.linden.tattoos.editor")
local ready = require("tests.ink_ready")

-- The suggested camera for each printed ID, starting with Klammerherz.
local regions = {25, 38, 26, 45, 29, 37, 16, 33, 44, 41, 17, 35}
local pan = {[17]=112, [29]=-26, [33]=-27, [44]=-14}

-- The fourth column ends at Nachtloge. The other three continue to Fundstücke.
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
    assert(studio.catalogue == 35)
    active = key.right
    studio:control()
    assert(studio.catalogue == 1)
    for column, last in ipairs({33, 34, 35, 32}) do
        studio.catalogue, active = column, key.up
        studio:control()
        assert(studio.catalogue == last)
        active = key.down
        studio:control()
        assert(studio.catalogue == column)
    end
    studio:browse()
    studio:edit("motif", 308)
    active = key.right
    studio:control()
    assert(studio.design.motif == 1 and studio.page == 1)
    active = key.left
    studio:control()
    assert(studio.design.motif == 308 and studio.page == 35)
    input = original
end

-- Select a two-by-two page through the same buttons used in both studios.
local function selectTile(studio, id)
    local page = Catalog.pages[id]
    Mouse.press(studio, studio:layout().browse)
    Mouse.press(studio, studio:layout().groups[page])
    assert(studio.page == page and not studio.catalogue and not studio.layer)
    local tiles = studio:layout().tiles
    assert(#tiles == 4)
    Mouse.press(studio, tiles[(id-297)%4+1])
    assert(studio.design.motif == id and studio.design.size == Catalog.sizes[id])
    assert(not studio:layout().wrap)
end

-- Keep the anchor fixed for the strength comparison, then move, rotate and replay the design.
local function adjust(studio, render)
    local original, steps = studio.layer, #studio.history
    local panel = studio:layout()
    for percent = 5, 100, 5 do
        Mouse.press(studio, panel.controls[5], (percent-5)/95)
        assert(studio.design.strength == percent)
        if percent == 5 or percent == 50 then render("betrieb-strength-" .. percent) end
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
    render("betrieb-adjusted")
    local inbox = Inbox.new()
    local sum = Layer.check(Layer.initial, studio.layer)
    inbox:receive(("inkp 1 1 0 1 %08x  %s"):format(sum, studio.layer))
    studio.editor.preview.player.ink = ready(inbox, 1)
    render("betrieb-loaded")
    while #studio.history > steps do studio:undo() end
    assert(studio.layer == original)
end

return function(editor, render, body)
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
    selectTile(studio, 308)
    render("betrieb-compact")
    window.resize(1200,790)
    studio:wear(true)
    for i, region in ipairs(regions) do
        local id = 296+i
        studio:edit("remove")
        studio:focus(region)
        editor.preview.panX = pan[region] or 0
        selectTile(studio, id)
        if region == 16 or region == 17 then
            render("betrieb-outfit-bare-" .. id)
            studio:wear(false)
        end
        render("betrieb-bare-" .. id)
        Mouse.click(studio, 360, 395)
        assert(not studio.covered and Layer.valid(studio.layer, body), id)
        render("betrieb-" .. id)
        if not studio.outfit then
            studio:wear(true)
            render("betrieb-outfit-" .. id)
        end
        if id == 299 then adjust(studio, render) end
    end
    editor.studio, editor.draft = original, saved
    editor.preview.player.ink = original.original
    original:focus(11)
    print("PASS Fundstücke | 12 studio placements, controls, undo and replay on body", body)
end
