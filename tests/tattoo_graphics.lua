local Mouse = require("tests.tattoo_camera")
local Ink = require("games.linden.tattoos.codec")
local Layer = require("games.linden.tattoos.layer")
local Studios = require("games.linden.tattoos.studios")
local Look = require("games.linden.character.look")

-- Exercise the clothing slots and the comparison shortcut through the same input path.
local function switch(studio, index)
    local original = input
    local tab = studio:layout().rack[index]
    input = {
        pressed = function(k) return not tab and k == string.byte("V") end,
        position = function() if tab then return tab.cx, tab.cy end return 0, 0 end,
        clicked = function(button) return tab and button == 0 end,
        mouse = function() return false end,
    }
    studio:control()
    input = original
end

-- Drive the actual K action with an in-memory session.
return function(client, game)
    local editor, me = client.editor, game.spawn(1, "Nora")
    local session = {players={me}, id=1, count=1, inbox=game.inbox.new(), managed=true}
    client.session = session
    window.limit(0)
    local sent
    function session:action(data) sent = data end
    -- An optional fourth argument picks one rig, so both can run side by side.
    local only = tonumber(arg[4])
    for body = only or 1, only or 2 do
        local center = Studios.center(body)
        me.x, me.z = center.x, center.z
        local look = Look.neutral()
        look.body, look.hair, look.skin = body, 43, body == 1 and 2 or 5
        look.bra, look.braColor, look.braPrint = 3, 14, 5
        look.briefs, look.briefsColor, look.briefsPrint = 4, 14, 5
        look.jacket, look.gloves, look.hat = 2, 2, 2
        if body == 2 then look.swim, look.swimColor, look.swimPrint = 3, 12, 7 end
        local code = Look.encode(look)
        me.state.look, editor.profile = code, {code=code, created=true}
        session.profile = editor.profile
        local designs = {}
        for i = 1, #Ink.regions do
            local design = Ink.default()
            design.motif, design.dye = (i-1)%32+1, 1+(i%8)
            designs[i] = design
        end
        session.inbox:receive("inkp 1 " .. body .. " 0 0 00000001 " .. Ink.encode(designs) .. " ")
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
        require("tests.tattoo_gallery")(editor, render, body)
        if arg[3] == "schicht" then require("tests.tattoo_schicht_graphics")(editor, render, body) end
        if arg[3] == "kupferstille" then require("tests.tattoo_kupferstille_graphics")(editor, render, body) end
        if arg[3] == "schablonen" then require("tests.tattoo_stencils_graphics")(editor, render, body) end
        local book
        if arg[3] == "betrieb" or arg[3] == "revier" then
            book = require("tests.tattoo_" .. arg[3] .. "_graphics")
            require("tests.tattoo_folio_graphics")(editor, render, body, book)
        end
        require("tests.tattoo_edges")(editor, render, body)
        local function torso(x,y)
            Mouse.click(studio,x,y)
            local start = body == 1 and 40310 or 40724
            assert(studio.design.face >= start and studio.design.face < start+(body == 1 and 2726 or 2846))
        end
        local dimensions = require("games.linden.character.figure").fields
        for _, key in ipairs(dimensions) do editor.draft[key] = 9 end
        render("volume-before")
        torso(360,410)
        render("volume")
        studio:edit("remove")
        for _, key in ipairs(dimensions) do editor.draft[key] = look[key] end
        assert(Look.encode(editor.draft) == code)
        render("front")
        Mouse.zoom(studio, render)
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
        Mouse.turn(studio,render,115,20,-170,true)
        render("side-before")
        torso(360,440)
        render("side")
        Mouse.turn(studio,render,0,85,-145,false)
        studio:edit("motif", 52)
        render("lower-before")
        torso(485,400)
        render("lower")
        print("contour", body, studio.design.face, studio.layer)
        studio:edit("dye", 10)
        render("grey")
        studio:edit("motif", 60)
        Mouse.turn(studio,render,-115,20,-170,true)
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
        studio:focus(11)
        view.zoom = 0.72
        view.player.yaw = 0.22
        render("zoom-before")
        torso(365,360)
        render("zoom")
        studio:focus(29)
        local tag = body == 1 and "underwear" or "swim"
        for _,slot in ipairs({1,3,4,7,12,15,16}) do switch(studio,slot) end
        render(tag .. "-arm-before")
        switch(studio)
        render("arm-before")
        assert(studio:place(360,395))
        render("arm")
        local expected, ink, history = studio.layer, view.player.ink, #studio.history
        switch(studio)
        render(tag .. "-arm")
        assert(not view.avatar.studio and studio:place(355,400))
        assert(studio.layer ~= expected and not studio.covered)
        studio:undo()
        assert(studio.layer == expected)
        ink = view.player.ink
        assert(view.avatar.look.gloves == 1 and view.avatar.look.jacket == 1)
        studio:focus(11)
        view.zoom, view.player.yaw, view.panX, view.pitch = 0, 0.15, 5, 0.03
        render(tag)
        switch(studio,6)
        render("cover")
        assert(view.avatar.look.bra == 14 and view.avatar.look.swim == 1)
        if body == 1 then
            assert(view.avatar.look.briefs == 4)
            switch(studio,13)
        end
        render("base")
        assert(view.avatar.look.lower == 5 and view.avatar.look.briefs == 1)
        switch(studio,13)
        if body == 1 then switch(studio,6) end
        for _,slot in ipairs({16,15,12,7,4,3,1}) do switch(studio,slot) end
        render("dressed")
        assert(not view.avatar.studio and view.avatar.code == code)
        assert(view.zoom == 0 and view.player.yaw == 0.15 and view.panX == 5 and view.pitch == 0.03)
        assert(view.avatar.ink == ink and #studio.history == history and not sent)
        assert(Look.encode(editor.draft) == code and studio.layer == expected)
        switch(studio)
        assert(not studio.outfit)
        switch(studio)
        assert(studio.outfit)
        if arg[3] == "schicht" then
            studio:edit("motif", body == 1 and 265 or 296)
            expected = studio.layer
        elseif arg[3] == "kupferstille" then
            studio:edit("motif", body == 1 and 321 or 380)
            expected = studio.layer
        elseif book then
            studio:edit("motif", body == 1 and book.first or book.first+11)
            expected = studio.layer
        end
        Mouse.press(studio, studio:layout().next)
        editor:sync(session)
        assert(editor.pending and sent == "app ink " .. body .. " 0 " .. body .. " " .. expected)
        local sum = ("%08x"):format(Layer.check(Layer.initial, expected))
        session.inbox:receive("inkp 1 " .. body .. " 0 1 " .. sum .. "  " .. expected)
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
        switch(editor.studio)
        editor.studio:save()
        assert(editor.studio.outfit and editor.error and not editor.pending)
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
    print("PASS both studios, rigs, legacy designs, picking, undo, colour, individual clothing slots and clinical confirmation")
end
