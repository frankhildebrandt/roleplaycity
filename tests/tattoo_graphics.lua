local Ink = require("games.linden.tattoos.codec")
local Studios = require("games.linden.tattoos.studios")
local Look = require("games.linden.character.look")

-- Drive the actual K action with an in-memory session. All previews keep the dedicated studio outfit.
return function(client, game)
    local editor, me = client.editor, game.spawn(1, "Nora")
    local session = {players={me}, id=1, count=1, inbox=game.inbox.new(), managed=true}
    client.session = session
    window.limit(0)
    local sent
    function session:action(data) sent = data end
    for body = 1, 2 do
        local center = Studios.center(body)
        me.x, me.z = center.x, center.z
        local look = Look.neutral()
        look.body, look.hair, look.skin = body, 43, body == 1 and 2 or 5
        local code = Look.encode(look)
        me.state.look, editor.profile = code, {code=code, created=true}
        session.profile = editor.profile
        local designs = {}
        for i = 1, #Ink.regions do
            local design = Ink.default()
            design.motif, design.dye = (i-1)%32+1, 1+(i%8)
            designs[i] = design
        end
        session.inbox.ink[1] = Ink.encode(designs)
        client:action("editor")
        assert(editor.active and editor.studio)
        local studio = editor.studio
        for _, width in ipairs({1200, 560}) do
            window.resize(width, width == 560 and 420 or 790)
            client.actors:update({me}, 1)
            for _, region in ipairs({1, 11, 16, 29, 35, 44, 47}) do
                studio:focus(region)
                local name = ("build/ink-%d-%d-%02d.png"):format(body,width,region)
                client:render(1, name)
                assert(editor.preview.avatar.studio and editor.preview.avatar.ink == session.inbox.ink[1])
            end
        end
        studio:focus(29)
        studio:edit("remove")
        assert(#editor.preview.player.ink == 329)
        studio:undo()
        assert(editor.preview.player.ink == session.inbox.ink[1])
        studio:edit("motif", 3)
        studio:edit("dye", 3)
        studio:edit("size", 8)
        studio:edit("angle", 3)
        studio:edit("x", 6)
        studio:edit("y", 10)
        window.resize(1200, 790)
        client:render(1, "build/ink-edit-" .. body .. ".png")
        studio.outfit = true
        studio:preview()
        client:render(1, "build/ink-dressed-" .. body .. ".png")
        assert(not editor.preview.avatar.studio and editor.preview.avatar.code == code)
        local expected = editor.preview.player.ink
        studio:save()
        editor:sync(session)
        assert(editor.pending and sent == "app ink " .. expected)
        session.inbox:receive("studio saved")
        editor:sync(session)
        assert(not editor.active and me.state.look == code)
        sent = nil
    end
    print("PASS 2 studios, 2 bodies, both layouts, tattoo placement, undo, submit and civilian outfit")
end
