local Ink = require("games.linden.tattoos.codec")
local Layer = require("games.linden.tattoos.layer")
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
        session.inbox:receive("inks 1 " .. body .. " 0 00000001 " .. Ink.encode(designs))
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
        window.resize(1200, 790)
        studio:focus(11)
        local view = editor.preview
        local function render(tag)
            client:render(1, ("build/ink-%s-%d.png"):format(tag,body))
        end
        local function torso(x,y)
            assert(studio:place(x,y))
            local start = body == 1 and 40310 or 40724
            assert(studio.design.face >= start and studio.design.face < start+(body == 1 and 2726 or 2846))
        end
        render("front")
        torso(360,410)
        print("anchor", body, studio.design.face, studio.layer)
        render("placed")
        studio:edit("remove")
        assert(view.player.ink == session.inbox.ink[1])
        studio:undo()
        assert(view.player.ink.draft)
        studio:edit("motif", 49)
        studio:edit("angle", 47)
        studio:edit("size", 126)
        studio:contour(3)
        render("side-before")
        torso(360,440)
        render("side")
        studio:contour(2)
        studio:edit("motif", 52)
        render("lower-before")
        torso(485,400)
        render("lower")
        print("contour", body, studio.design.face, studio.layer)
        studio:edit("dye", 10)
        render("grey")
        studio:edit("motif", 60)
        studio:contour(1)
        render("blackout-before")
        torso(355,410)
        render("blackout")
        studio:edit("motif",41)
        studio:edit("dye",5)
        render("gothic")
        studio:edit("motif",1)
        studio:edit("dye",9)
        render("anchor")
        studio:edit("motif",49)
        view.zoom = 0.72
        view.player.yaw = 0.22
        render("zoom-before")
        torso(365,360)
        render("zoom")
        studio:focus(29)
        render("arm-before")
        assert(studio:place(360,395))
        render("arm")
        studio.outfit = true
        studio:preview()
        render("dressed")
        assert(not view.avatar.studio and view.avatar.code == code)
        local expected = studio.layer
        studio:save()
        editor:sync(session)
        assert(editor.pending and sent == "app ink " .. body .. " 0 " .. body .. " " .. expected)
        local sum = ("%08x"):format(Layer.check(Layer.initial, expected))
        session.inbox:receive("inks 1 " .. body .. " 1 " .. sum .. " " .. Ink.encode(designs))
        session.inbox:receive("inkp 1 " .. body .. " 0 " .. sum .. " " .. expected)
        session.inbox:receive("studio " .. body .. " saved")
        editor:sync(session)
        assert(not editor.active and me.state.look == code)
        sent = nil
        me.x, me.z = -140, -124
        client:action("use")
        assert(editor.studio.clinic and editor.studio.count == 49)
        editor.studio:save()
        editor:sync(session)
        assert(not sent and editor.studio.confirm)
        render("clinic")
        editor.studio:save()
        editor:sync(session)
        assert(sent == "app ink " .. body .. " 1 erase ALL")
        editor:finish()
        sent = nil
        me.x, me.z = center.x, center.z
        client:action("editor")
        editor.studio:save()
        assert(editor.error and not editor.pending)
        me.state.sitting = true
        editor:sync(session)
        assert(not editor.active and not sent)
        me.state.sitting = false
        client:action("editor")
        me.x = center.x+30
        editor:sync(session)
        assert(not editor.active and not sent)
        me.x = center.x
        client:action("editor")
        session.closed = true
        editor:sync(session)
        assert(not editor.active and not sent)
        session.closed = nil
    end
    print("PASS both studios, rigs, legacy designs, picking, undo, colour, outfit and clinical confirmation")
end
