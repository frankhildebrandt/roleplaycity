-- A private car survives a restart with its state, its keys and its owner. It then waits in its garage.
local World = require("engine.world")
local Game = require("games.linden")
local Dealers = require("games.linden.ownership.dealers")
local Lots = require("games.linden.berth.lots")
local Register = require("games.linden.ownership.register")
local Road = require("games.linden.ownership.road")
local Condition = require("games.linden.replication.condition")
local Tuning = require("games.linden.vehicles.tuning")
local models = require("games.linden.vehicles.catalog")

return function(database)
    local world = World.new(Game.layout)
    Game.prepare(world)
    local function restart()
        assert(database:flush(5))
        world.deeds = Register.new()
        world.deeds:load(database)
        return world.deeds
    end

    local deeds, garage = restart(), Dealers.osttor
    local deed = deeds:issue("Mira:0", 2, Tuning.stock, Condition.new, garage.id)
    local gone = deeds:issue("Mira:0", 1, Tuning.stock, Condition.new, garage.id)
    Road.bring(world, deed, assert(Road.room(world, garage, 2)))
    local fit = Tuning.decode(models[2], Tuning.stock)
    fit.paint = 24
    Tuning.apply(deed.car, Tuning.encode(fit))
    deed.car.energy = deed.car.energy / 2
    Road.watch(world)
    deeds:grant(deed, "Emil O'Neil:0")
    deeds:grant(deed, "Zoe:0")
    deeds:revoke(deed, "Zoe:0")
    local energy = deed.car.energy
    Road.store(world, deed, "suedhafen")

    local again = restart()
    local kept = again.plates[deed.plate]
    assert(#again:of("Mira:0") == 2 and kept.kind == 2 and kept.code == deed.code and kept.garage == "suedhafen" and not kept.car)
    assert(kept.keys["Emil O'Neil:0"] and not kept.keys["Zoe:0"] and #again:of("Emil O'Neil:0") == 1)
    Road.bring(world, kept, assert(Road.room(world, Lots.suedhafen, 2)))
    assert(kept.car.plate == deed.plate and kept.car.fit.paint == 24 and math.abs(kept.car.energy - energy) < 0.01)

    -- A driver of Berth keeps to the time over a restart.
    Road.store(world, kept, "suedhafen")
    again:move(kept, "civic", 2000)
    again = restart()
    kept = again.plates[deed.plate]
    assert(kept.garage == "civic" and kept.arrives == 2000 and #again:land(1999) == 0)
    assert(again:land(2000)[1] == kept and not kept.arrives and #again:land(3000) == 0)
    assert(not restart().plates[deed.plate].arrives)

    -- The police keeps a towed car over a restart, and a reason that no longer exists sets it free.
    for _, locked in ipairs({true, false}) do
        world.deeds:impound(world.deeds.plates[deed.plate], "flucht", locked)
        local held = restart().plates[deed.plate].impound
        assert(held.reason == "flucht" and held.locked == locked)
    end
    database:read("UPDATE cars SET impound = 'vergessen' WHERE plate = '" .. deed.plate .. "'")
    assert(not restart().plates[deed.plate].impound)
    world.deeds:impound(world.deeds.plates[deed.plate])
    assert(not restart().plates[deed.plate].impound)
    again = world.deeds

    -- A new figure keeps the cars. An update can withdraw a part or close a garage.
    again:inherit("Mira:0", "Mira:1")
    again:inherit("Emil O'Neil:0", "Emil O'Neil:1")
    assert(database:flush(5))
    database:read("UPDATE cars SET code = 'zz', garage = 'closed' WHERE plate = '" .. gone.plate .. "'")
    local last = restart()
    assert(#last:of("Mira:1") == 2 and #last:of("Mira:0") == 0 and #last:of("Emil O'Neil:0") == 0)
    assert(last.plates[gone.plate].code == Tuning.stock and last.plates[gone.plate].garage == garage.id)
end
