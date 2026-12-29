local Fixture = require("tests.admin.fixture")
local Protocol = require("engine.protocol")
local Menu = require("games.linden.admin.menu")

-- Capture real game frames with the ordinary server dispatch, synthetic admissions and a temporary profile.
return function(client, game)
    local f, me, inbox, server = Fixture()
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    function session:action(data)
        f.sim.tick = f.sim.tick + 15
        server:receive(me.id, Protocol.events, data)
    end
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(16.5, 7254)
    local hud = client.hud
    local sender = game.replication.sender(f.sim.world)
    local receiver = game.replication.receiver(client.world)
    local function syncFleet()
        sender:step(f.sim.tick, session.players, function(_, data) assert(receiver:receive(data)) end)
        receiver:update(0.1)
    end
    window.limit(0)
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and "build/admin-" .. name .. ".png")
    end
    local function sample(name)
        local started = clock.now()
        for i = 1, 150 do
            draw()
            if i >= 8 and clock.now() - started > 0.52 then break end
        end
        draw(name)
    end
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        local suffix = "-" .. size[1]
        me.x, me.z, me.yaw = -0.5, 6.35, 0
        client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.075, 0, 3.45
        f:admin(me, "debug 1", "updated")
        f:admin(me, "immortal 1", "updated")
        draw()
        hud.device, hud.app = "admin", "admin"
        hud.admin = Menu.new(hud, client.style.view(client))
        draw("menue" .. suffix)
        hud.admin:select(2)
        draw("inventar" .. suffix)
        hud.admin:select(3)
        hud.admin.amount = "125,50"
        draw("geld" .. suffix)
        hud.admin:select(4)
        hud.admin.index = 8
        draw("fahrzeuge" .. suffix)
        hud:dismiss()
        f:admin(me, "flight fly", "updated")
        for _ = 1, 100 do game.step(f.sim.world, me, {x=0, z=0, run=true}, 1/60) end
        assert(math.abs(me.state.lift - 10) < 0.001)
        client.camera.pitch, client.camera.yaw = 0.40, 0.25
        sample("flug" .. suffix)
        f:admin(me, "flight noclip", "updated")
        for _ = 1, 115 do game.step(f.sim.world, me, {x=0, z=-1, run=true}, 1/60) end
        assert(me.z < -20 and me.state.lift > 20)
        client.camera.pitch, client.camera.yaw = 0.38, -0.17
        sample("noclip" .. suffix)
        f:admin(me, "flight off", "landed")
        me.x, me.z, me.yaw = -0.5, 6.35, 0
        client.camera.pitch, client.camera.yaw = 0.075, 0
        sample("debug" .. suffix)
        f:admin(me, "vehicle 10", "parked")
        local id = me.admin.car.id
        syncFleet()
        assert(client.world.vehicles.list[id].kind == 10)
        client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.24, 0.45, 5
        sample("auto" .. suffix)
        f:roles(me, {moderation = true})
        f.sim.tick = f.sim.tick+3
        syncFleet()
        assert(not inbox.admin and not client.world.vehicles.list[id])
        draw("ohne-rechte" .. suffix)
        f:roles(me, {leadership = true})
    end
    print("PASS admin panel, catalogue, cash, vehicles, debug, flight, noclip and revocation at both sizes")
end
