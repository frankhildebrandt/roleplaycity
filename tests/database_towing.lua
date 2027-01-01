-- A towed rental keeps its number in the fleet over a restart, a private car only its plate. They never mix.
local Condition = require("games.linden.replication.condition")
local Fixture = require("tests.economy.fixture")
local Fleet = require("games.linden.admin.fleet")
local Impound = require("games.linden.ownership.impound")
local Ownership = require("games.linden.ownership.service")
local Road = require("games.linden.ownership.road")
local Roster = require("games.linden.jobs.roster")
local Tuning = require("games.linden.vehicles.tuning")
local kind = 2

-- `connect` opens another connection to the same empty schema for every run of the server.
return function(connect)
    local database = connect()
    local f = Fixture.new(nil, database)
    local store, world, police = f.store, f.sim.world, f.sim.service.police
    local ben, plate = f:join(1, "Ben"), nil

    local function restart()
        assert(database:flush(5))
        database = connect()
        f = Fixture.new(store, database)
        world, police = f.sim.world, f.sim.service.police
        ben = f:join(1, "Ben")
        return world.deeds.plates[plate]
    end

    local deed = world.deeds:issue(Roster.figure(ben), kind, Tuning.stock, Condition.new, Impound.id)
    plate = deed.plate
    Road.bring(world, deed, assert(Road.room(world, Impound, kind)))
    local first = deed.car.id
    local id = assert(Fleet.available(world.vehicles, nil, kind))
    local rented = Fleet.add(world.vehicles, id, {x = -108, z = 60, yaw = 0})
    rented.keeper, ben.rental = ben, rented
    assert(id ~= first and police.impound:tow(rented, "Mira"))
    Ownership.tow(f.sim.service, deed, "flucht", true)

    -- Only the rental is back on its bay. The private car gets any other number.
    deed = restart()
    assert(not deed.car and deed.impound.locked and not world.vehicles.list[first])
    assert(world.vehicles.list[id].impound and not world.vehicles.list[id].plate)
    Ownership.free(f.sim.service, deed)
    ben.x, ben.z = Impound.x, Impound.z
    ben.economy.bank = 50000
    f:action(ben, "redeem 25000 " .. plate, "paid")
    assert(deed.car and deed.car.id ~= id and not deed.car.impound)

    -- Once the police releases the rental, its number is free for the private car, and nothing of the yard sticks to it.
    police.impound:free(world.vehicles.list[id])
    assert(not world.vehicles.list[id] and deed.car)
    Road.store(world, deed, Impound.id)
    Road.bring(world, deed, {id = id, pose = Fleet.clear(world, kind, Impound.bays[1])})
    deed = restart()
    assert(not deed.car and not deed.impound and not world.vehicles.list[id])
end
