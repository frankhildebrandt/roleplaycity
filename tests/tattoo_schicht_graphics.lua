local Catalog = require("games.linden.tattoos.catalog")
local Inbox = require("games.linden.social.inbox")
local Layer = require("games.linden.tattoos.layer")
local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Studio = require("games.linden.tattoos.editor")
local ready = require("tests.ink_ready")

-- Pick the same patch of unmarked skin on both rigs, then change only the selected cell.
local views = {
    {29, 265, 286},
    {25, 266, 272, 275, 281, 283, 290},
    {16, 267, 288, 293, 294, 296},
    {43, 268, 274, 291},
    {42, 269, 284},
    {37, 270, 282, 287, 292},
    {35, 271, 295},
    {33, 276, 277},
    {26, 273, 278, 285, 289},
    {45, 279, 280},
}

local function choose(studio, id)
    local page = Catalog.pages[id]
    Mouse.press(studio, studio:layout().browse)
    Mouse.press(studio, studio:layout().groups[page])
    assert(studio.page == page and not studio.catalogue)
    Mouse.press(studio, studio:layout().tiles[(id-265)%8+1])
    assert(studio.design.motif == id and studio.design.size == Catalog.sizes[id])
end

-- Replay the half-strength layer on fresh skin and cover it with a jacket.
local function replay(studio, render)
    Mouse.press(studio, studio:layout().controls[5], 9/19)
    assert(studio.design.strength == 50)
    render("schicht-half")
    local player = studio.editor.preview.player
    local inbox = Inbox.new()
    local sum = Layer.check(Layer.initial, studio.layer)
    inbox:receive(("inkp 1 1 0 1 %08x  %s"):format(sum, studio.layer))
    player.ink = ready(inbox, 1)
    render("schicht-loaded")
    studio:toggle(3)
    render("schicht-jacket")
    player.ink = studio.original
    render("schicht-jacket-before")
    studio:toggle(3)
    studio:undo()
    assert(studio.design.strength == 100)
end

return function(editor, render, body)
    local original, saved = editor.studio, editor.draft
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, body == 1 and 2 or 5, 9
    look.jacket, look.outfit, look.trousers, look.shoes = 2, 8, 8, 4
    look.bra, look.briefs, look.socks = 4, 5, 4
    editor.draft = look
    local studio = Studio.new(editor, body, {base="", count=0})
    editor.studio, editor.preview.player.ink = studio, studio.original
    studio:toggle(3)
    local seen = {}
    for _, view in ipairs(views) do
        local region = view[1]
        studio:edit("remove")
        studio:focus(region)
        if region == 16 then
            studio:wear(true)
            render("schicht-outfit-bare")
        end
        studio:wear(region ~= 16)
        if region == 33 then editor.preview.panX = -27 end
        if region == 29 then editor.preview.panX = -10 end
        render("schicht-bare-" .. region)
        for i = 2, #view do
            local id = view[i]
            assert(not seen[id])
            seen[id] = true
            choose(studio, id)
            if i == 2 then Mouse.click(studio, 360, 395) end
            assert(not studio.covered and Layer.valid(studio.layer, body), id)
            render("schicht-" .. id)
            if id == 281 then replay(studio, render) end
            if id == 296 then
                studio:wear(true)
                render("schicht-outfit-296")
            end
        end
    end
    for id = 265, 296 do assert(seen[id], id) end
    editor.studio, editor.draft = original, saved
    editor.preview.player.ink = original.original
    original:focus(11)
    print("PASS Schichtwechsel | 32 motifs selected and placed on body", body)
end
