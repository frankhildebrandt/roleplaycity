local Atlas = require("games.linden.island.atlas")
local Beards = require("games.linden.character.beard_catalog")
local Hair = require("games.linden.character.hair_catalog")
local Look = require("games.linden.character.look")
local Templates = require("games.linden.editor.templates")

-- Use the hidden client and a local session, without opening a connection or a microphone.
return function(client, game)
    local editor, player = client.editor, game.spawn(1, "Local")
    client.session = {players = {player}, id = 1, count = 1, inbox = game.inbox.new()}
    window.limit(0)
    local function capture(name, width)
        client.actors:update(client.session.players, 1)
        client:render(1, ("build/frisuren-%s-%d.png"):format(name, width))
        local visible = editor.preview.avatar.look
        local draft = (editor.picker or editor).draft
        assert(visible.hair == draft.hair and visible.beard == draft.beard and visible.beardCut == draft.beardCut)
        assert(visible.mask == 1 and visible.hat == (editor.preview.view == "hair" and 1 or draft.hat))
    end
    for _, size in ipairs({{1240, 780}, {560, 420}}) do
        window.resize(unpack(size))
        local width = size[1]
        editor.profile = {code = Templates.codes[2]}
        editor:beginCreation(false)
        editor.form.name, editor.form.age = "Mia Albers", "29"
        editor.form:next()
        editor:select(4)
        editor:browse(1)
        editor.preview:angle(1)
        capture("auswahl", width)
        local picker = editor.picker
        picker:filter(unpack(Hair.cuts[#Hair.cuts], 2, 3))
        picker:choose(#picker.ids)
        assert(picker.draft.hair == #Hair.cuts)
        editor.preview:angle(2)
        capture("profil", width)
        editor.preview:angle(3)
        capture("hinten", width)
        editor:save()
        assert(editor.registration and not editor.pending)
        editor:finish()

        local origin = Atlas.targets.friseur.origin
        local a = math.rad(origin.yaw)
        player.x, player.z = origin.x - math.sin(a) * 3, origin.z - math.cos(a) * 3
        local look = Look.decode(Templates.codes[5])
        look.hat, look.mask, look.hair = 2, 2, 51
        editor.profile = {name = "Jan Hansen", code = Look.encode(look)}
        client:action("editor")
        assert(editor.mode == "salon" and editor.page == 4)
        editor.preview:angle(1)
        capture("friseur", width)
        editor:browse(1)
        capture("front", width)
        assert(editor.preview.notice and Look.encode(editor.draft) == editor.profile.code)
        editor:cancel()

        editor:browse(3)
        editor.picker:filter(#editor.picker.groups)
        editor.picker:choose(#editor.picker.ids - 1)
        assert(editor.picker.draft.hairDye == editor.picker:chosen())
        capture("faerbung", width)
        editor:save()
        capture("gefaerbt", width)

        editor:browse(4)
        for view, name in ipairs({"bart", "bart-profil", "bart-hinten"}) do
            editor.preview:angle(view)
            capture(name, width)
        end
        editor.picker:filter(0, #Beards.styles)
        editor.picker:choose(#editor.picker.ids)
        assert(editor.picker:chosen() == #Beards.cuts and editor.preview.notice)
        capture("vollbart", width)
        editor:save()
        assert(editor.draft.beardCut == Look.limits.beardCut and editor.draft.beard == 1)
        editor:cancel()
    end
    print("PASS hair, dye and beard picker in creation and salon at two resolutions")
end
