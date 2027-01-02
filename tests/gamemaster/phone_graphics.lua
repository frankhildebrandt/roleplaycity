local Fixture = require("tests.admin.fixture")

local texts = {
    kurz = {"Hafenamt", "Die Fähre nach Klint fällt heute Abend aus. Ein Ersatzboot legt um 21 Uhr an der Kaje ab."},
    lang = {"Freiwillige Feuerwehr Lindenholm", ("W"):rep(180)},
}

-- Capture how an announcement reaches a player: the preview, the page on both devices, its end and the own name.
return function(client, game)
    local f, me, inbox = Fixture()
    local master = f:join(2, "Mira")
    f:roles(master, {gamemaster = true})
    f:advance(1)
    f.sim.service:update()
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    session.profile.name = "Özlem Brandt"
    function session:action(data)
        f.sim.tick = f.sim.tick + 15
        f.sim.service:receive(me, data:match("^app (.+)$"))
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(16.5, 7254)
    client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.1, 0.3, 3.45
    local hud = client.hud
    hud.notifications = true
    window.limit(0)
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and "build/gamemaster-phone-" .. name .. ".png")
    end
    local function direct(line)
        f.sim.tick = f.sim.tick + 15
        f.sim.service:receive(master, "direct " .. line)
    end
    local serial = 0
    local function announce(name)
        direct(("run notice all 0 5 %s\t%s"):format(unpack(texts[name])))
        serial = serial + 1
        assert(inbox.announcements[tostring(serial)])
        inbox.alert.at = clock.now() - 0.6
    end
    local function view() return client.style.view(client) end
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        local suffix = "-" .. size[1]
        hud:dismiss()
        draw()
        announce("kurz")
        draw("vorschau" .. suffix)
        hud:launch("tablet", view())
        draw()
        direct("stop notice " .. serial)
        announce("kurz")
        draw("banner" .. suffix)
        direct("stop notice " .. serial)
        for _, name in ipairs({"kurz", "lang"}) do
            announce(name)
            local id = tostring(serial)
            draw()
            for _, device in ipairs({"phone", "tablet"}) do
                hud:launch(device, view())
                hud:show("announcement", view(), id)
                draw(name .. "-" .. device .. suffix)
            end
            direct("stop notice " .. id)
        end
        draw("beendet" .. suffix)
        hud:launch("phone", view())
        hud:show("contacts", view())
        draw("kontakte" .. suffix)
    end
    print("PASS announcements on the phone and the tablet at both sizes")
end
