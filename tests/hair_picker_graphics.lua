local Atlas = require("games.linden.island.atlas")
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
        assert(visible.hair == (editor.picker or editor).draft.hair)
        assert(visible.hat == 1 and visible.mask == 1)
    end
    for _, size in ipairs({{1240, 780}, {560, 420}}) do
        window.resize(unpack(size))
        local width = size[1]
        editor.profile = {code = Templates.codes[2]}
        editor:beginCreation(false)
        editor.form.name, editor.form.age = "Mia Albers", "29"
        editor.form:next()
        editor:select(4)
        editor:browseHair()
        editor.preview:angle(1)
        capture("auswahl", width)
        local picker = editor.picker
        picker:filter(3, 5)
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
        editor:browseHair()
        capture("front", width)
        assert(editor.preview.notice and Look.encode(editor.draft) == editor.profile.code)
        editor:cancel()
        editor:cancel()
    end
    print("PASS hair picker in creation and salon at two resolutions")
end
