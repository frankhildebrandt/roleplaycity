local Catalog = require("games.linden.tattoos.catalog")
local Inbox = require("games.linden.social.inbox")
local Layer = require("games.linden.tattoos.layer")
local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Studio = require("games.linden.tattoos.editor")
local ready = require("tests.ink_ready")

-- Region, magnification, then the designs placed on the same bare patch. Large plates need a wider view.
local views = {
    {25, 1, 321, 323, 326, 331, 333, 335, 341, 343, 353, 361, 370, 373, 374},
    {26, 1, 322, 325, 332, 337, 348, 350, 355, 358, 360, 367, 369},
    {29, 1, 330, 334, 339, 340, 344, 351, 352, 354, 366, 375},
    {30, 1, 329, 342, 345, 346, 347, 364},
    {35, 1, 376},
    {37, 1, 327, 338, 357, 368},
    {38, 1, 324, 359, 362, 365},
    {41, 1, 336},
    {43, 1, 363},
    {11, .8, 377},
    {7, .75, 349},
    {16, 1, 328, 356},
    {16, .72, 379},
    {21, .85, 378},
    {25, .52, 371},
    {26, .52, 372},
    {38, .5, 380},
}
-- Offsets of the click in pixels. Everything else lands in the middle of the view.
local aim = {[349] = {0, 70}, [371] = {4, 92}, [372] = {-4, 92}, [377] = {0, -25}, [379] = {0, 48}, [380] = {80, 73}}

-- Two sleeves and one leg built from separate layers, seen from a normal playing distance.
local sets = {
    {name = "arm-links", near = 25, zoom = .52, {370, 25, 90, 0, -178}, {321, 25, 215, 0, -2}, {341, 25, 165, 0, 170, true},
     {355, 29, 160, 12, 6}, {342, 29, 180, 0, 158, true}},
    {name = "arm-rechts", near = 26, zoom = .52, {372, 26, 590, -4, 92, false, .52}, {345, 30, 200, 0, 142, true}},
    {name = "bein", near = 38, zoom = .5, {380, 38, 900, 80, 73, false, .5}},
}

local function choose(studio, id)
    local page = Catalog.pages[id]
    Mouse.press(studio, studio:layout().browse)
    Mouse.press(studio, studio:layout().groups[page])
    assert(studio.page == page and not studio.catalogue)
    Mouse.press(studio, studio:layout().tiles[(id-321)%10+1])
    assert(studio.design.motif == id and studio.design.size == Catalog.sizes[id])
    assert((studio:layout().wrap ~= nil) == Layer.canWrap(id))
end

local function look(studio, region, magnification)
    studio:focus(region)
    studio.editor.preview.magnification = magnification
end

local function receive(studio, layers)
    local data = table.concat(layers)
    local inbox = Inbox.new()
    inbox:receive(("inkp 1 1 0 %d %08x  %s"):format(#layers, Layer.check(Layer.initial, data), data))
    return ready(inbox, 1)
end

-- Fade and replay the last design of the new block, then hide it below a jacket.
local function replay(studio, render, bare)
    Mouse.press(studio, studio:layout().controls[5], 9/19)
    assert(studio.design.strength == 50)
    render("half")
    local player = studio.editor.preview.player
    player.ink = receive(studio, {studio.layer})
    render("loaded")
    studio:toggle(3)
    render("jacket")
    player.ink = studio.original
    render("jacket-before")
    studio:toggle(3)
    studio:undo()
    assert(studio.design.strength == 100)
end

local function combine(studio, render, set)
    local layers = {}
    for _, item in ipairs(set) do
        local id, region, size, x, y, wrap, magnification = unpack(item)
        studio:edit("remove")
        look(studio, region, magnification or 1)
        studio:edit("motif", id)
        studio:edit("size", size)
        studio:edit("wrap", wrap or false)
        render("setzen")
        Mouse.click(studio, 360+x, 395+y)
        assert(Layer.valid(studio.layer, studio.design.body), id)
        layers[#layers+1] = studio.layer
    end
    studio:edit("remove")
    local view = studio.editor.preview
    local player = view.player
    player.ink = receive(studio, layers)
    look(studio, set.near, set.zoom)
    render("nah-" .. set.name)
    view.zoom, view.magnification = 0, 1
    render("figur-" .. set.name)
    player.ink = studio.original
end

return function(editor, capture, body)
    local function render(tag) capture("kupferstille-" .. tag) end
    local original, saved = editor.studio, editor.draft
    local figure = Look.neutral()
    figure.body, figure.skin, figure.hair = body, body == 1 and 2 or 5, 9
    figure.outfit, figure.trousers, figure.shoes = 8, 8, 4
    figure.bra, figure.briefs, figure.socks = 4, 5, 4
    figure.jacket = 2
    editor.draft = figure
    local studio = Studio.new(editor, body, {base="", count=0})
    editor.studio, editor.preview.player.ink = studio, studio.original
    studio:toggle(3)
    window.resize(560, 420)
    studio:browse()
    studio.catalogue = 44
    render("stile-klein")
    window.resize(1200, 790)
    render("stile")
    studio:browse()
    studio:edit("motif", 321)
    render("seite")
    local seen = 0
    for _, view in ipairs(views) do
        local region, magnification = view[1], view[2]
        studio:edit("remove")
        look(studio, region, magnification)
        studio:wear(region ~= 16 and region ~= 21 and region ~= 11)
        look(studio, region, magnification)
        render(("bare-%d-%d"):format(region, magnification*100))
        for i = 3, #view do
            local id = view[i]
            choose(studio, id)
            if Layer.canWrap(id) then studio:edit("wrap", true) end
            local at = aim[id] or {0, 0}
            if i == 3 then Mouse.click(studio, 360+at[1], 395+at[2]) end
            assert(not studio.covered and Layer.valid(studio.layer, body), id)
            render(id)
            -- The studio view draws the torso as a plain form. Show the same layer on skin as well.
            if not studio.outfit then
                studio:wear(true)
                render(id .. "-haut")
                studio:wear(false)
                look(studio, region, magnification)
            end
            if id == 322 then replay(studio, render) end
            if Layer.canWrap(id) then studio:edit("wrap", false) end
            seen = seen+1
        end
    end
    assert(seen == 60)
    studio:wear(true)
    for _, set in ipairs(sets) do combine(studio, render, set) end
    editor.studio, editor.draft = original, saved
    editor.preview.player.ink = original.original
    original:focus(11)
    print("PASS Kupferstille | 60 motifs selected and placed on body", body)
end
