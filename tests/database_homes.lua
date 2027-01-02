-- A contract for a flat survives restarts with its keys, its lock and the time that is left. It also runs out while
-- nobody is there. `connect` opens another connection to the same empty schema for every run of the server.
local Fixture = require("tests.economy.fixture")
local Leases = require("games.linden.klint.homes.leases")
local Schema = require("games.linden.social.schema")
local Stock = require("games.linden.klint.homes.stock")
local own = require("games.linden.tenancy.schema")
local rent = require("games.linden.tenancy.rent").quote

-- The server before this step keeps running on a newer database.
local function previous(connect)
    local database, older = connect(), {}
    for _, sql in ipairs(Schema) do if sql ~= own then older[#older + 1] = sql else break end end
    database:migrate(older)
    database:read("INSERT INTO phones (number, figure) VALUES (100001, 'Jule:0')")
    database:migrate(Schema)
    database:migrate(older)
    assert(database:read("SELECT count(*) FROM phones")[1][1] == "1" and #database:read("SELECT tenant FROM rentals") == 0)
end

return function(connect)
    previous(connect)
    Stock.all()
    local unit, second = Stock.units["slate-mason-6/2a"], Stock.units["slate-mason-6/2b"]
    local real, ahead, store, database, game = clock.unix, 0
    clock.unix = function() return real() + ahead end
    local function start()
        database = connect()
        game = Fixture.new(store, database)
        store = game.store
        return game.sim.world.leases, game.sim.service.tenancy
    end
    local function stop()
        for id in pairs(game.sim.players) do game.sim:leave(id) end
        assert(database:flush(5) and database:waiting() == 0)
    end
    local function visit(player, flat)
        local space = flat.spaces[1]
        player.x, player.z = flat.building:point((space.x1 + space.x2)/2, (space.z1 + space.z2)/2)
        player.state.floor = space.level or flat.level
    end

    local leases = start()
    local anna, annas = game:join(1, "Anna")
    local ben = game:join(2, "Ben")
    anna.economy.bank, ben.economy.bank = 1000000, 1000000
    visit(anna, unit)
    visit(ben, unit)
    local order = ("home %d rent %s"):format(rent(unit), unit.id)
    game:action(anna, order, "paid")
    game:action(ben, order, "taken")
    leases:grant(leases:of("Anna:0", unit.id), "Ben:0")
    leases:grant(leases:of("Anna:0", unit.id), "Carla:0")
    leases:revoke(leases:of("Anna:0", unit.id), "Carla:0")
    leases:lock(leases:of("Anna:0", unit.id), false)
    local ends = leases:of("Anna:0", unit.id).ends
    -- A second contract of the same figure has its own time, lock and keys.
    local box = require("games.linden.tenancy.units").get("cinder-yard/nw1")
    leases:grant(leases:sign("Anna:0", box, math.floor(clock.unix()) - 86400), "Dora:0")
    stop()

    leases = start()
    local lease = leases:of("Anna:0", unit.id)
    assert(leases.units[unit.id] == lease and lease.ends == ends and lease.keys["Ben:0"] and not lease.keys["Carla:0"])
    assert(not lease.locked)
    local other = leases:of("Anna:0", box.id)
    assert(other.locked and other.ends < ends and other.keys["Dora:0"] and not other.keys["Ben:0"])
    anna, annas = game:join(1, "Anna")
    assert(#annas.homes:contracts() == 2 and annas.homes.keys[unit.id].mine and annas.homes.city[unit.id] == "open")
    anna.economy.bank = 1000000
    game:action(anna, ("home %d extend %s"):format(rent(unit), unit.id), "paid")
    leases:lock(lease, true)
    stop()

    leases = start()
    assert(leases:of("Anna:0", unit.id).ends == ends + Leases.term and leases:of("Anna:0", unit.id).locked)
    -- The same contract follows a new figure.
    leases:inherit("Anna:0", "Anna:1")
    stop()
    leases = start()
    assert(leases:of("Anna:1", box.id).keys["Dora:0"] and leases:of("Anna:1", unit.id).keys["Ben:0"] and not leases:of("Anna:0", unit.id))
    leases:inherit("Anna:1", "Anna:0")
    stop()

    -- It runs out while everybody is away. Somebody else rents the flat before the tenant hears of it.
    ahead = 61 * 86400
    leases = start()
    assert(not next(leases.units) and leases.tenants["Anna:0"][unit.id] and leases.tenants["Anna:0"][box.id])
    ben = game:join(2, "Ben")
    ben.economy.bank = 1000000
    visit(ben, unit)
    game:action(ben, order, "paid")
    stop()
    leases = start()
    assert(leases.units[unit.id].tenant == "Ben:0" and not next(leases:of("Ben:0", unit.id).keys))
    local before = store:read("Anna")
    anna, annas = game:join(1, "Anna")
    assert(annas.alert.title == "Mietvertrag abgelaufen" and not annas.homes:contracts()[1] and before)
    stop()
    leases = start()
    assert(not leases.tenants["Anna:0"] and leases:of("Ben:0", unit.id))

    -- An update took a flat away. Its contract rests, and its keys do not open the next flat.
    stop()
    local reader = connect()
    reader:read("UPDATE rentals SET unit = 'gone/1a' WHERE tenant = 'Ben:0'")
    reader:read("INSERT INTO rental_keys VALUES ('Ben:0', 'gone/1a', 'Anna:0')")
    leases = start()
    assert(not next(leases.units))
    ben = game:join(2, "Ben")
    ben.economy.bank = 1000000
    visit(ben, second)
    game:action(ben, ("home %d rent %s"):format(rent(second), second.id), "paid")
    stop()
    leases = start()
    assert(leases:of("Ben:0", second.id).unit == second.id and not next(leases:of("Ben:0", second.id).keys))
    leases:finish(leases:of("Ben:0", second.id))
    leases:forget(leases.tenants["Ben:0"][second.id])
    stop()
    -- The resting contract waits for the flat to come back with another update.
    local rows = connect():read("SELECT unit FROM rentals")
    assert(#rows == 1 and rows[1][1] == "gone/1a")
    clock.unix = real
end
