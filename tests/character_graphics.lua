local Atlas = require("games.linden.island.atlas")
local Templates = require("games.linden.editor.templates")
local Holdings = require("tests.holdings")

-- Render through the real client without touching the network, local saves or audio devices.
return function(client, game)
    local player = game.spawn(1, "Local")
    local session = {managed = true, id = 1, count = 1, players = {player}, inbox = game.inbox.new()}
    local editor = client.editor
    client.session = session
    window.limit(0)
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(1.0, "build/" .. name .. ".png")
    end
    for _, size in ipairs({{1240, 780}, {560, 420}}) do
        window.resize(unpack(size))
        local suffix = "-" .. size[1]
        player.state.look = Templates.codes[5]
        player.closet = Holdings.initial(player.state.look)
        player.created, player.characterName, player.characterAge = false, nil, nil
        local function profile(status)
            session.profile = assert(game.characters.parse(game.characters.packet(player, status)))
            editor:sync(session)
        end
        player.consentDue = true
        profile("ready")
        assert(editor.mode == "terms")
        draw("regeln" .. suffix)
        player.consentDue = nil
        profile("ready")
        assert(editor.form)
        editor.form.name, editor.form.age = "Mia Albers", "29"
        draw("anlegen" .. suffix)
        editor.form:next()
        draw("aussehen" .. suffix)
        editor:select(2)
        for _, body in ipairs({1, 2}) do
            editor:set("body", body)
            for _, value in ipairs({1, 7}) do
                editor:set("chest", value)
                editor:set("bust", value)
                editor:set("neckline", value == 1 and 1 or 5)
                draw(("koerper-%d-%d"):format(body, value) .. suffix)
            end
        end
        editor:select(2, 3)
        local before = editor.draft
        editor.draft = require("games.linden.character.look").decode(Templates.codes[16])
        draw("silhouette-editor" .. suffix)
        editor.draft = before
        editor:select(5, 8)
        editor:set("top", 22)
        draw("kollektion" .. suffix)
        editor:select(5, 4)
        editor:set("bottom", 2)
        editor:set("socks", 4)
        for _, cut in ipairs({17, 22, 29}) do
            editor:set("shoeCut", cut)
            draw("schuhprobe-" .. cut .. suffix)
        end
        editor:select(5, 14)
        editor:set("stockingLength", 17)
        editor:set("stockingsCuff", 15)
        editor:set("stockingsColor", 3)
        editor:set("stockingsWeave", 2)
        draw("strumpfprobe" .. suffix)
        editor:set("beard", 1)
        editor:select(2, 2)
        editor:set("bustL", 4)
        editor:set("liftR", 2)
        draw("brustdetails" .. suffix)
        player.created, player.characterName, player.characterAge = true, "Mia Albers", 29
        player.resetGranted = true
        profile("saved")
        client:action("sheet")
        for i, slot in ipairs(require("games.linden.editor.slots")) do
            editor:visit(slot)
            draw("garderobe-" .. i .. suffix)
        end
        editor.rack:visit(require("games.linden.editor.slots").of(29))
        draw("garderobe-socken" .. suffix)
        assert(editor.preview.notice and editor:layout().zoom.w > 0)
        editor.preview.zoom = 0
        draw("garderobe-kombination" .. suffix)
        assert(not editor.preview.notice and editor.preview.player.state.look == player.state.look)
        editor:confirmReset()
        draw("neuanfang" .. suffix)
        editor:finish()
        for _, name in ipairs({"wind", "friseur"}) do
            local origin = Atlas.targets[name].origin
            local a = math.rad(origin.yaw)
            player.x, player.z = origin.x - math.sin(a)*3, origin.z - math.cos(a)*3
            client:action("editor")
            assert(editor.mode == Atlas.targets[name].service)
            draw("editor-" .. name .. suffix)
            editor:cancel()
        end
        player.x, player.z = -0.5, 6.35
        client:action("settings")
        for i = 1, 4 do
            client.settings.page = i
            draw("optionen-" .. i .. suffix)
        end
        client.settings:cancel()
    end
    print("PASS registration, wardrobe, reset, shops, salon and settings at two resolutions")
end
