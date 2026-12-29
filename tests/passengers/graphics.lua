local Actors = require("engine.client.actors")
local Chassis = require("games.linden.vehicles.chassis")
local Client = require("engine.client")
local Devices = require("tests.devices")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Protocol = require("engine.protocol")
local Session = require("engine.client.session")
local Simulation = require("engine.simulation")
local Snapshots = require("engine.snapshots")
local Templates = require("games.linden.editor.templates")
local Windows = require("games.linden.vehicles.windows")

-- Only the transport is local. Exercise the native client with real snapshots and simulated PCM.
local devices = Devices.new(73)
local client = Client.new(Game, {name = "Gast", slot = 0, hidden = true}, devices)
local session, sim, sender, remote, car
local time = 0
local heard = {}
window.limit(0)
assert(not window.visible())

local function fleet(id)
    sim = Simulation.new(Game)
    car, remote = sim.world.vehicles.list[id], client.world.vehicles.list[id]
    sender = Game.replication.sender(sim.world)
    for i, seat in ipairs(car.spec.seats) do
        local p = assert(sim:join(i, "Gast"..i))
        p.state.look = Templates.codes[(i*3) % (#Templates.names-1)+2]
        p.x, p.z = Chassis.point(car, seat.door.side*(car.spec.halfWidth+0.445), seat.door.z)
        assert(sim:action(p, "use") and p.state.car == id)
        if p.state.seat ~= i then assert(sim.world.vehicles:change(p, i)) end
    end
    local host = {poll = function() return "" end, disconnect = function() end}
    function host:send(_, channel, _, data)
        local speaker = sim.players[session.id]
        if channel == Protocol.events then
            assert(sim:action(speaker, data))
        elseif channel == Protocol.voice then
            local packet, line = Protocol.readAudio(data)
            sim:voice(speaker, packet, function(peer, frame) heard[peer] = frame end, line)
        end
    end
    session = setmetatable({game = Game, host = host, tick = -1, inbox = Game.inbox.new(), players = {},
        replication = Game.replication.receiver(client.world)}, Session)
    client.session = session
    client.actors = Actors.new(client.style.snap)
end

local function sync(observer, dt)
    for _ = 1, 9 do sim:step() end
    session.id = observer
    local function receive(data, reliable)
        session:receive(reliable and Protocol.events or Protocol.movement, data)
    end
    sender:step(sim.tick, {[observer] = sim.players[observer]}, function(_, ...) receive(...) end)
    Snapshots.new():encode(sim, sim.players[observer], Protocol.rows(sim), receive)
    assert(session.tick == sim.tick and session.count == sim.count)
    assert(client:poll(dt) and remote.driver == car.driver and remote.windows == car.windows)
    client.world.environment = Game.environment.preview(14)
    time = time+dt
end

local function interior(name, seat)
    client.camera.first = true
    sync(seat, 1)
    client:render(time, "build/passengers-"..name..".png")
    local m = client.scene.avatars[seat].motion
    local eye = client.camera.eye
    assert(client.scene.avatars[seat].inside and client.camera.inside)
    assert(m.eyeX == eye.x and m.eyeZ == eye.z and m.ground+m.eyeY == eye.y)
    assert(not window.visible())
end

local function exterior(name, x, height, z, focus, fov)
    local scene, actors = client.scene, client.actors.visible
    local p = actors[session.id]
    local u, v = Chassis.point(remote, x, z)
    local camera = {eye = {x = u, y = remote.y+height, z = v},
        target = {x = remote.x, y = remote.y+focus, z = remote.z},
        yaw = math.atan2(remote.x-u, v-remote.z)}
    local previous = scene.graphics.fov
    scene.graphics.fov = fov
    scene:update(p, actors, time, true)
    scene:render(p, actors, camera, time)
    assert(window.screenshot("build/passengers-"..name..".png"))
    window.finish()
    scene.graphics.fov = previous
    for i, seat in ipairs(car.spec.seats) do
        local motion = scene.avatars[i].motion
        local a, b = Chassis.point(remote, seat.x, seat.z)
        assert(motion.vehicle == remote and (a-motion.x)^2 + (b-motion.z)^2 < 0.01)
    end
    assert(not window.visible())
end

fleet(1)
interior("driver", 1)
client.camera:look(0, 0.18, 0)
interior("wheel", 1)
interior("front", 2)
client.camera:look(-0.49, 0.56, 0)
interior("lap", 2)
interior("rear", 4)
client:transmit(true, true)
assert(heard[2] and heard[2]:byte(2) == 255 and devices.stats.captured > 0)
client:transmit(false, false)
exterior("closed", 4.1, 1.47, -1.05, 0.92, 33)
client:action("window")
sync(4, 0.26)
assert(Windows.drop(remote, 4) == 0.5 and Windows.drop(remote, 2) == 0)
exterior("half", 4.1, 1.47, -1.05, 0.92, 33)
sync(4, 0.26)
assert(Windows.drop(remote, 4) == 1 and Windows.drop(remote, 2) == 0)
exterior("open", 4.1, 1.47, -1.05, 0.92, 33)

-- Render the seats during vehicle interpolation, then hand the wheel to the rear passenger.
local start = remote.x
for _ = 1, 6 do
    sim:input(sim.players[1], {x = 0, z = -1})
    sim:input(sim.players[4], {x = 1, z = 1, run = true})
    sync(4, 1/60)
    client:render(time)
    for id, avatar in pairs(client.scene.avatars) do
        local seat = remote.spec.seats[id]
        local x, z = Chassis.point(remote, seat.x, seat.z)
        assert((avatar.motion.x-x)^2 + (avatar.motion.z-z)^2 < 0.01)
    end
end
assert(remote.x > start+0.3 and remote.speed > 1 and remote.steer == 0)
sim:leave(1)
sync(4, 0.15)
assert(not remote.driver and remote.speed == 0 and session.players[4].state.seat == 4)
client:action("seat:1")
interior("takeover", 4)
assert(remote.driver == 4 and client.camera.placeIndex == 1 and not client.scene.avatars[1])
client:action("window")
sync(4, 0.52)
assert(remote.windows == 9 and Windows.drop(remote, 1) == 1 and Windows.drop(remote, 4) == 1)

-- A mask or a mascot hood must never cover the driver's first-person view.
local suit = Look.neutral()
for _, cut in ipairs({12, 17}) do
    suit.costume = cut
    sim.players[4].state.look = Look.encode(suit)
    interior("costume-"..cut, 4)
end

fleet(11)
interior("bus", 18)
exterior("saloon", 10, 2.44, -3, 1.48, 37)
fleet(12)
interior("truck", 2)
exterior("cab", 4.1, 2.03, -6.7, 1.43, 41)
local height = client.scene.avatars[2].motion.ground
client:action("use")
sync(2, 1/60)
client:render(time)
local leaving = client.scene.avatars[2].motion
assert(not leaving.vehicle and leaving.seated > 0 and math.abs(leaving.ground-height) < 0.05)
fleet(15)
interior("bench", 7)
exterior("van", 2.32, 1.64, -0.46, 1.16, 62)
fleet(16)
interior("compact", 3)
exterior("coupe", -4.63, 1.57, 0.5, 0.95, 31)
fleet(21)
interior("sport", 1)
require("games.linden.replication.garage").toggle(sim.world, sim.players[1], sim.tick)
sync(1, 3)
assert(remote.open and remote.roof == 1)
exterior("roadster", 4.5, 2.4, -2.7, 0.84, 36)
fleet(17)
interior("bike", 1)
client:close()
assert(devices.stats.opens == devices.stats.closes)
print("PASS hidden native client | snapshots, driver, passengers, bus, truck, windows and simulated voice")
