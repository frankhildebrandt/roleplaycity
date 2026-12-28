local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Layer = require("games.linden.tattoos.layer")
local Studio = require("games.linden.tattoos.editor")

-- Exercise a clothed click and the same journal entry in both views.
return function(editor, render, body)
    local original, saved = editor.studio, editor.draft
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers, look.hair = body, 1, 8, 8, 9
    look.bra, look.braColor, look.braPrint, look.briefs, look.shoes = 4, 14, 5, 5, 4
    local view = editor.preview
    editor.draft = look
    local studio = Studio.new(editor, body, original.original)
    editor.studio = studio
    studio:wear(true)
    studio:focus(11)
    studio:edit("motif", 35)
    view.player.yaw = -0.84
    view.pitch = 0.087
    render("cassette-before")
    Mouse.click(studio, 445,445)
    local cassette = studio.layer
    assert(Layer.valid(cassette, body) and not studio.covered)
    render("cassette")
    studio:wear(false)
    render("cassette-studio")
    assert(studio.layer == cassette)
    studio:wear(true)
    render("cassette-return")
    Mouse.click(studio, body == 1 and 420 or 400, 426)
    assert(studio.covered and studio.layer ~= cassette)
    local covered = studio.layer
    render("strap")
    studio:wear(false)
    render("strap-studio")
    assert(covered == studio.layer)
    studio:undo()
    assert(studio.layer == cassette and not studio.covered)

    -- Compose a new canvas from the wire value alone, as on a fresh game connection.
    local canvas = InkCanvas.new()
    assert(canvas:append(cassette))
    studio:wear(true)
    view.player.ink = {base=original.original.base, canvas=canvas, count=1}
    render("cassette-loaded")
    studio:wear(false)
    studio:focus(19)
    view.player.yaw = -2.54
    view.pitch = -0.26
    studio:edit("motif", 63)
    studio:edit("dye", 2)
    studio:edit("remove")
    render("moon-before")
    Mouse.click(studio, 320,477)
    assert(Layer.valid(studio.layer, body))
    render("moon")
    studio:wear(true)
    render("moon-worn")
    studio:focus(25)
    studio:edit("motif", 33)
    studio:edit("size", 235)
    studio:edit("dye", 9)
    studio:edit("remove")
    render("pin-before")
    Mouse.click(studio, 360,395)
    assert(Layer.valid(studio.layer, body) and not studio.covered)
    render("pin")
    local pin = studio.layer
    view.player.yaw = view.player.yaw + 1.37
    render("pin-around")
    studio:edit("remove")
    render("pin-around-before")
    studio:undo()
    assert(studio.layer == pin)
    editor.studio, editor.draft = original, saved
    view.player.ink = original.original
    original:focus(11)
end
