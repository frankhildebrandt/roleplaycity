-- Everything that hangs on a figure when it starts over, in one server with its database: the jobs end under the old name,
-- the flat and its keys follow, borrowed keys stay behind, and a weapon in the cupboard loses its owner but not its number.
-- `connect` opens another connection to the same empty schema for every run of the server.
local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Firearms = require("games.linden.police.firearms")
local Record = require("games.linden.economy.record")
local Stock = require("games.linden.klint.homes.stock")
local by = {name = "Ada", account = "Ada"}

local function start(connect, store)
    local database = connect()
    local game = Fixture.new(store, database)
    return {game = game, database = database, world = game.sim.world, service = game.sim.service,
            arms = game.sim.service.police.firearms}
end

local function stop(run)
    for id in pairs(run.game.sim.players) do run.game.sim:leave(id) end
    assert(run.database:flush(5) and run.database:waiting() == 0)
end

-- Anna has a flat with a pistol in the cupboard, Ben has one too, and each gave the other a key.
local function settle(run, anna, ben)
    local now = math.floor(clock.unix())
    for figure, unit in pairs({["Anna:0"] = "slate-mason-6/2a", ["Ben:0"] = "slate-mason-6/2b"}) do
        run.world.leases:sign(figure, Stock.units[unit], now)
    end
    run.world.leases:grant(run.world.leases:of("Anna:0", "slate-mason-6/2a"), "Ben:0")
    run.world.leases:grant(run.world.leases:of("Ben:0", "slate-mason-6/2b"), "Anna:0")
    local armed, pistol = Record.copy(anna.economy), Bags.article("pistol")
    assert(not Bags.stow(armed.pocket, pistol))
    anna.economy = armed
    local entries = run.arms:entries(anna, armed)
    run.arms:hand(anna, entries, {id = "cupboard", key = "b1", slots = {pistol}})
    return assert(entries[pistol]).serial
end

-- What has to be true right after the new start and after every restart.
local function check(run, serial, retired)
    local leases, roster, entry = run.world.leases, run.world.roster, run.arms.bySerial[serial]
    assert(#roster:ranks("Anna:0") == 0 and #roster:ranks("Anna:1") == 0 and #roster:ranks("Ben:0") == 1)
    assert(not leases:of("Anna:0", "slate-mason-6/2a") and leases:of("Anna:1", "slate-mason-6/2a").keys["Ben:0"] and not leases:of("Ben:0", "slate-mason-6/2b").keys["Anna:0"])
    assert(entry and not entry.owner and entry.bag == "b1" and entry.state == Firearms.laid)
    assert(not run.service.directory.numbers[retired] and not run.service.directory.figures["Anna:0"])
end

return function(connect)
    Stock.all()
    local run = start(connect)
    local anna, ben = run.game:join(1, "Anna"), run.game:join(2, "Ben")
    local roster, ranks = run.world.roster, run.world.jobs.ranks
    for _, id in ipairs({3, 7}) do roster:assign("Anna:0", ranks[id], "Anna", by) end
    roster:assign("Ben:0", ranks[3], "Ben", by)
    local serial, retired = settle(run, anna, ben), anna.number
    local called = run.service.directory:called(retired)

    run.service:leave(anna)
    anna.resetUsed = true
    run.service:join(anna)
    check(run, serial, retired)
    assert(run.game.inbox[1].homes:contracts()[1].unit.id == "slate-mason-6/2a")
    stop(run)
    local log = connect():read("SELECT subject, after FROM job_log WHERE figure = 'Anna:0' ORDER BY id DESC LIMIT 2")
    assert(#log == 2 and called ~= "Anna")
    for _, row in ipairs(log) do assert(row[1] == called and row[2] == "-") end

    run = start(connect, run.game.store)
    check(run, serial, retired)
    stop(run)
end
