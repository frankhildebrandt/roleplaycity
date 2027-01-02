local Consent = require("games.linden.character.consent")
local Holdings = require("tests.holdings")
local PackageServer = require("engine.packages.server")
local example = require("tests.packages.example")
local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")

-- The second peer stays connected across multiple edits and must also receive a live removal.
return function(server, owner, name, path, write, await, connect)
    local sim, packages = server.sim, assert(server.packages)
    local author = sim.players[owner.id]
    local source = example()
    local id = "U_WorkshopGuest"
    local visitor, file = connect(id, id, true)
    visitor:action("agree " .. Consent.version)
    visitor:action("start 24 " .. Holdings.basic(visitor.profile.code) .. " Arne Larsen")
    await(visitor, function() return visitor.profile.created end)
    local guest = sim.players[visitor.id]
    local fleet = sim.world.vehicles
    local car = fleet.list[1]
    guest.x, guest.z = Chassis.point(car, -1.48, 0)
    assert(fleet:use(guest, sim.players))
    -- Compare at each publication boundary. Hunger and thirst keep ticking between network frames.
    local apply = packages.apply
    function packages:apply(body)
        local before, other = assert(Game.profile.encode(author)), assert(Game.profile.encode(guest))
        local x, z, speed = car.x, car.z, car.speed
        local packet, err, id = apply(self, body)
        assert(car.driver == guest.id and guest.state.car == car.id)
        assert(car == fleet.list[car.id] and x == car.x and z == car.z and speed == car.speed)
        assert(before == Game.profile.encode(author) and other == Game.profile.encode(guest))
        return packet, err, id
    end
    local function sync(revision)
        await(owner, function()
            visitor:poll()
            return owner.packages.live.revision == revision and visitor.packages.live.revision == revision
                and not owner.packages.pending
        end)
        assert(owner.packages.live:packet() == visitor.packages.live:packet())
        assert(visitor.packages.live:packet() == packages.live:packet())
        assert(sim.players[owner.id] == author and sim.players[visitor.id] == guest)
    end
    local function publish(body, revision)
        await(owner, function() return (author.admin.tick or 0)+14 < sim.tick end)
        local preview = assert(owner.packages:stage(body))
        preview.displayed = true
        local function send(msg) owner:action(msg) end
        owner.packages:publish(send)
        assert(not owner.packages.pending and packages.live.revision == revision-1)
        owner.packages:publish(send)
        assert(owner.packages.pending)
        sync(revision)
        assert(not owner.packages.preview and owner.packages.note == "Freigabe bestätigt")
    end

    assert(owner.packages.connected and visitor.packages.connected)
    assert(not visitor.inbox.admin)
    visitor:action("deploy 0 put\n" .. source)
    local tick = sim.tick
    await(visitor, function() return sim.tick > tick+5 end)
    assert(packages.live.revision == 0)
    visitor:move(0, -1, false)
    await(visitor, function() return car.speed > 0 end)
    publish("put\n" .. source, 1)
    publish("put\n" .. source:gsub("19:00", "22:30"), 2)
    assert(visitor.packages.live.byID.tiedje.closes == 22*60+30)
    local disk = PackageServer.new(Game.packages, assert(arg[3]))
    assert(disk.live:packet() == packages.live:packet())

    local peer, record = connect("U_Cafe", "U_Cafe", true)
    await(peer, function() return peer.packages.live.revision == 2 end)
    assert(peer.packages.live:packet() == packages.live:packet())
    write(record, nil)
    server.admissions.nextCheck = 0
    await(peer, function() return peer.closed and sim.count == 2 end)
    server.admissions.nextCheck = math.huge
    publish("drop\ntiedje", 3)
    assert(not next(visitor.packages.active.apps))
    publish("put\n" .. source, 4)
    assert(#visitor.packages.active.list == 1 and #visitor.packages.active.timers == 1)
    packages.apply = nil

    -- Withdrawal between displaying a preview and pressing the button must win.
    write(path, name .. "\ndevelopment")
    owner:action("deploy 4 drop\ntiedje")
    await(owner, function() return not owner.inbox.admin end)
    assert(packages.live.revision == 4 and packages.live.byID.tiedje)
    write(path, name .. "\nleadership")
    write(file, nil)
    server.admissions.nextCheck = 0
    await(owner, function() visitor:poll() return owner.inbox.admin and sim.count == 1 end)
    server.admissions.nextCheck = math.huge
end
