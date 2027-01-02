local Fixture = require("tests.admin.fixture")
local Menu = require("games.linden.gamemaster.menu")
local Protocol = require("engine.protocol")

local warning = "Achtung, Sturmflut: Der Hafen von Lindenholm ist ab sofort gesperrt. Bitte verlasst die Kaje und "
    .. "bringt Boote und Fahrzeuge in Sicherheit. Wir melden uns um 21 Uhr wieder."

-- Capture every tab of the menu with a busy evening behind it: announcements, weather, roles, scenes and a full log.
return function(client, game)
    local f, me, inbox, server = Fixture()
    f:roles(me, {gamemaster = true})
    f.sim.environment = game.environment.new()
    me.characterName = "Friederike von Hohenstein"
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(data)
        f.sim.tick = f.sim.tick + 30
        server:receive(1, Protocol.events, data)
    end
    f.sim.introduce = function(id, status)
        f.inbox[id] = f.inbox[id]:follow(status)
        if id == 1 then session.inbox, session.players[1] = f.inbox[id], f.sim.players[id] end
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(16.5, 7254)
    client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.075, 0, 3.45
    f.sim.service.gamemaster:update()
    local function direct(line) session:action("app direct " .. line) end
    for _, name in ipairs({"Schmugglernacht", "Hafenfest mit Feuerwerk an der Kaje", "Überfall auf die Inselbank",
                           "Stromausfall in Klint", "Regatta", "Großbrand in der Speicherstadt", "Nebelhorn",
                           "Besuch aus dem Ministerium", "Ölunfall", "Winterball"}) do
        direct("scene " .. name:gsub("^(Hafenfest mit Feuerwerk).*", "%1 am Kai"))
    end
    direct("keep 6 notice lindenholm 0 30 Freiwillige Feuerwehr Lindenholm\t"
        .. "Die Speicherstadt ist gesperrt. Haltet die Zufahrt frei.")
    direct("keep 6 weather fog 300 60")
    direct("keep 6 clock 1290 120 60")
    direct("keep 6 role 54 " .. me.state.look .. " Brandmeister Hinnerk Petersen")
    f.sim.service.gamemaster.scenes:add(f.sim.service.gamemaster.scenes.list[6], "weather storm 30 30")
    direct("keep 6 notice near 250 10 Einsatzleitung\tDas Feuer ist unter Kontrolle.")
    direct("keep 5 weather sun 60 120")
    direct("run notice lindenholm 0 30 Hafenmeisterei Lindenholm\t" .. warning)
    direct("run notice near 100 60 Wirtin im Backbord\tHeute Abend spielt die Kapelle. Der erste Tee geht aufs Haus.")
    direct("run weather storm 120 60")
    direct("run clock 1290 60 240")
    local other = f:join(2, "Nora")
    f:roles(other, {gamemaster = true})
    other.characterName = "Mira Özdemir"
    f.sim.service.gamemaster:update()
    f.sim.service:receive(other, "direct run role 61 " .. other.state.look .. " Kapitän Hinnerk Brandt")

    local hud = client.hud
    window.limit(0)
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and "build/gamemaster-" .. name .. ".png")
    end
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        hud.sheets.gamemaster = nil
        local suffix = "-" .. size[1]
        local function open()
            hud.device, hud.app = "gamemaster", "gamemaster"
            hud.counter = Menu.open(hud, client.style.view(client))
            return hud.counter
        end
        draw()
        local menu = open()
        draw("laeuft" .. suffix)
        menu.sheet.scene = nil
        menu:select(2)
        draw("durchsage-leer" .. suffix)
        menu.sheet.scene = 6
        local rows = menu.sheet.forms.notice.rows()
        rows[1].field.value, rows[2].field.value, rows[3].at = "Freiwillige Feuerwehr Lindenholm", warning, 6
        menu:go(2)
        draw("durchsage" .. suffix)
        menu:go(6)
        menu:say("vehicle")
        draw("durchsage-antwort" .. suffix)
        menu:select(3)
        draw("himmel" .. suffix)
        menu.sheet.forms.sky.rows()[1].at = 2
        menu:go(2)
        draw("uhrzeit" .. suffix)
        menu:select(4)
        rows = menu.sheet.forms.role.rows()
        rows[1].field.value, rows[2].field.value = "Kapitän Hinnerk Brandt-Petersen", "61"
        menu:say("started")
        draw("rolle" .. suffix)
        menu:select(5)
        menu:go(3)
        draw("szenen" .. suffix)
        menu.inside = true
        menu:go(3)
        draw("szene" .. suffix)
        menu:go(1)
        menu.sure = true
        draw("szene-loeschen" .. suffix)
        menu:select(6)
        draw("protokoll" .. suffix)
        direct("run hide")
        menu:select(1)
        draw("unsichtbar" .. suffix)
        hud:dismiss()
        draw("unsichtbar-hinweis" .. suffix)
        direct("stop hide")
        f.sim.service.gamemaster:update()
        direct("run role 34 " .. me.state.look .. " Özlem Kaya")
        draw()
        open():select(4)
        draw("gastrolle" .. suffix)
        hud:dismiss()
        session.profile = game.characters.parse(game.characters.packet(session.players[1], "guest"))
        client.editor:sync(session)
        client:action("editor")
        draw("aussehen" .. suffix)
        client.editor:finish()
        direct("stop role")
        draw()
    end
    require("tests.cast.graphics")(client, game, f, session)
    require("tests.gamemaster.phone_graphics")(client, game)
    print("PASS menu of the game masters at both sizes")
end
