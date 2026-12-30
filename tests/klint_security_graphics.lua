local Fixture = require("tests.admin.fixture")
local Scanner = require("games.linden.klint.airport.scanner")
local Whitelist = require("games.linden.klint.airport.whitelist")

-- Capture the security lane and the team's marks: check3d klint_security.
return function(client, game)
    local f, me, inbox = Fixture()
    local sim, world = f.sim, f.sim.world
    local session = {game = game, managed = true, id = me.id, count = 3, players = sim.players, inbox = inbox}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session = session
    client.editor:sync(session)
    local function stand(p, x, z, yaw)
        p.x, p.z, p.yaw = x, z, yaw
        sim.interest:update(p)
        world.occupants:update(p)
    end
    local guest, admitted = f:join(2, "Guest"), f:join(3, "Admitted")
    guest.teamRoles, admitted.teamRoles = {}, {whitelist = true}
    stand(me, 59.4, 13080.6, 0)
    stand(guest, Scanner.x, Scanner.z - 0.5, math.pi)
    stand(admitted, 61.3, 13077.4, math.pi)
    client.world.environment = game.environment.preview(12, 7254)
    window.limit(0)
    local function draw(name)
        for i = 1, 40 do
            -- Hold the lamps at a fixed moment of their flash.
            client.world.environment.seconds = 7254.1
            client.actors:update(session.players, 1)
            client:render(clock.now(), i == 40 and "build/security-" .. name .. ".png" or nil)
        end
    end
    local gate = client.world.objects.airportSecurity
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.06, 0, 3.4
        f:roles(me, {support = true, whitelist = true})
        Whitelist.update(sim.service)
        assert(inbox.marks and inbox.marks[2] and not inbox.marks[1] and not inbox.marks[3])
        client.world.open[gate.alarmId] = nil
        draw("ruhe-" .. size[1])
        client.world.open[gate.alarmId] = true
        draw("alarm-" .. size[1])
        stand(me, 65.54, 13075.3, math.pi)
        stand(guest, 66.5, 13078.15, 0)
        client.world.open[gate.alarmId] = nil
        client.camera.yaw = math.pi
        draw("schalter-" .. size[1])
        stand(me, 59.4, 13080.6, 0)
        stand(guest, Scanner.x, Scanner.z - 0.5, math.pi)
        client.camera.yaw = 0
        f:roles(me, {whitelist = true})
        Whitelist.update(sim.service)
        assert(not inbox.marks)
        client.world.open[gate.alarmId] = nil
        draw("ohne-rolle-" .. size[1])
    end
    print("PASS security lane, alarm and whitelist marks at both sizes")
end
