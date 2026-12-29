local Fixture = require("tests.admin.fixture")
local Protocol = require("engine.protocol")
local Menu = require("games.linden.admin.menu")
local Client = require("engine.packages.client")
local Source = require("engine.packages.source")
local Bridge = require("games.linden.packages.bridge")
local Package = require("games.linden.packages.menu")

-- Use a real renderer, a private fixture and the same dispatch as the client. Never connect to a game server.
return function(client, game)
    local f, me, inbox, server = Fixture()
    local packs = Client.new(game.packages)
    local session = {game=game, managed=true, id=1, count=1, players={me}, inbox=inbox, packages=packs}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(data)
        assert(not data:match("^deploy"))
        f.sim.tick = f.sim.tick + 15
        server:receive(me.id, Protocol.events, data)
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(14.5, 7254)
    local hud = client.hud
    local output = arg[3] or "build"
    assert(os.ensureDirectory(output))
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and output .. "/lua-" .. name .. ".png")
    end
    local function view() return client.style.view(client) end
    window.limit(0)
    window.resize(1280, 800)
    me.x, me.z, me.yaw = 1304.63, -2402.52, 0
    client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.285, 0, 2.85
    assert(packs:receive("0"))
    for _ = 1, 25 do draw() end
    draw("vorher")
    if arg[4] then
        local path = arg[4]
        assert(path:match("/test%-werkstatt/%.roleplaycity/linden/werkstatt$") and os.ensureDirectory(path))
        Bridge.enable(packs, path)
        assert(require("engine.publish")(path .. "/ready", "ok"))
        local deadline = clock.now()+70
        repeat
            draw()
            clock.sleep(12)
            local file = io.open(path .. "/done","rb")
            if file then file:close() break end
        until clock.now() > deadline
        assert(clock.now() < deadline)
        assert(not packs.preview and #packs.active.list == 0)
        Bridge.disable(packs)
    end

    local spec = assert(Source.compile("tiedje", game.packages))
    local put = "put\n" .. spec.code
    for _ = 1, 2 do
        assert(packs:stage(put))
        draw()
        assert(#client.scene.objects.extras == 9 and packs.preview.displayed)
        assert(Package.near(view()).id == "tiedje")
    end
    draw("tisch")
    for _, size in ipairs({{1280,800},{560,420}}) do
        window.resize(unpack(size))
        local suffix = "-" .. size[1]
        hud:launch("phone", view())
        hud.page = 2
        draw("app" .. suffix)
        hud:press("package tiedje", view())
        assert(hud.app == "package")
        draw("karte" .. suffix)
        hud.command = "k"
        hud:show("commands", view())
        draw("befehl" .. suffix)
        hud:dismiss()
        hud.device, hud.app = "admin", "admin"
        hud.admin = Menu.new(hud, view())
        hud.admin:select(5)
        draw("werkstatt" .. suffix)
        packs:publish(function() error("first click must not send") end)
        assert(packs.confirm)
        draw("freigabe" .. suffix)
        hud:dismiss(true)
        assert(packs:stage(put))
        draw()
    end
    window.resize(1280,800)
    packs:reset()
    draw("nachher")
    assert(#client.scene.objects.extras == 0)
    print("PASS packages | live camera, two reloads, menu, command, approval, removal")
end
