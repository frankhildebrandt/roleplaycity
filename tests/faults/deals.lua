local Aid = require("games.linden.aid")
local Book = require("games.linden.treasury.book")
local Bonds = require("games.linden.police.bonds")
local Care = require("games.linden.combat.care")
local Cells = require("games.linden.ground.cells")
local Condition = require("games.linden.replication.condition")
local Consume = require("games.linden.consume")
local Damage = require("games.linden.vehicles.damage")
local Dealers = require("games.linden.ownership.dealers")
local Exhibits = require("games.linden.police.exhibits")
local Fleet = require("games.linden.admin.fleet")
local Garages = require("games.linden.ownership.garages")
local Host = require("tests.faults.host")
local Impound = require("games.linden.ownership.impound")
local Kit = require("tests.luggage")
local Lots = require("games.linden.berth.lots")
local Protocol = require("engine.protocol")
local Records = require("games.linden.records.service")
local Register = require("games.linden.ownership.register")
local Rental = require("games.linden.klint.rental.service")
local Scene = require("tests.police.scene")
local Tickets = require("games.linden.records.tickets")
local Transfer = require("games.linden.berth.transfer")
local Tuning = require("games.linden.vehicles.tuning")
local Wounds = require("games.linden.combat.wounds")
local Wealth = require("tests.faults.wealth")
-- Break every kind of deal off with a Lua error at many points of its course. What is saved afterwards must be the state
-- before the deal or the one after it, for everybody involved.
local s = Scene.new()
local f, sim, world = s.f, s.sim, s.sim.world
local server, host = Host.serve(sim)
local field = Scene.field

-- These only change fields and queue one statement each. A deal that got this far is through. A loop cannot fail either.
local solid = {
    [Register.issue] = true, [Register.move] = true, [Register.impound] = true,
    [Damage.repair] = true, [Aid.effects.bandage] = true, [Care.begin] = true, [Bonds.cuff] = true,
    [Exhibits.add] = true, [Exhibits.remove] = true, [Tickets.pay] = true,
}

local loops = {[pairs] = true, [ipairs] = true, [next] = true, [ipairs({})] = true}

local function bookkeeping()
    local callee = debug.getinfo(3, "f").func
    if callee == Records.settle or loops[callee] then return true end
    for level = 3, math.huge do
        local info = debug.getinfo(level, "f")
        if not info then return false end
        if solid[info.func] then return true end
    end
end

local calls, writes = 0, {}
for _, method in ipairs({"write", "writePair", "writeAll"}) do
    local write = f.store[method]
    f.store[method] = function(...)
        writes[#writes + 1] = calls
        return write(...)
    end
end

-- Raise an error at the call with this number, or only count the calls up to each time something is saved and to the end.
local function interrupted(number, action)
    calls, writes = 0, {}
    debug.sethook(function()
        calls = calls + 1
        if number and calls >= number and not bookkeeping() then
            debug.sethook()
            error("private words")
        end
    end, "c")
    action()
    debug.sethook()
end

local closets = {}
for id, player in pairs(sim.players) do closets[id] = player.closet end

-- Everybody back at their place with the same things, whether they stayed or lost their connection.
local function reset()
    for id, name in ipairs({"Mira", "Emil", "Ben", "Ida", "Nora"}) do
        local player = sim.players[id] or f:join(id, name)
        sim.service.police.bonds:cuff(player)
        player.opened, player.care, player.closet = nil, nil, closets[id]
        Consume.stop(sim.service, player)
        Wounds.cure(player)
        player.state.activity, player.state.influence = nil, nil
        if player.state.car then world.vehicles:leave(player) end
        Rental.release(world, player)
        s:put(player, field.x, field.z + 8 * id)
        s:change(player, function(e)
            e.cash, e.bank, e.locker, e.lease = 50000, 90000000, nil, nil
            e.effect, e.remaining, e.risk = nil, 0, 0
            e.pocket, e.worn = Kit.fill("pocket", {water = 2, pistol = 1}), require("games.linden.economy.bags").new("worn")
        end)
    end
    s.car = nil
    s.chief, s.officer, s.ben, s.ida = sim.players[1], sim.players[2], sim.players[3], sim.players[4]
    for name in pairs(sim.service.ground.cells) do f.store:write(name, "ground1\n") end
    sim.service.ground.cells = {}
    for _, deed in pairs(world.deeds.plates) do if deed.car then Fleet.remove(world.vehicles, deed.car) end end
    world.deeds.plates, world.deeds.road, world.deeds.hauls = {}, {}, {}
    sim.service.records.tickets.list, sim.service.records.tickets.byID = {}, {}
    local police = sim.service.police
    police.tasks, police.exhibits.list, police.exhibits.byID = {}, {}, {}
    police.firearms.list, police.firearms.bySerial = {}, {}
    server.faults, host.closed = require("engine.faults").new(), {}
    Scene.shift(s.chief, 5)
    Scene.shift(s.officer, 1)
    sim.service.records.units:update()
end

local function at(player, place) s:put(player, place.x, place.z) end
local function trade(player, action) return player, ("econ %d %s"):format(player.economy.revision, action) end
local function own(garage) return world.deeds:issue("Ben:0", 2, Tuning.stock, Condition.new, garage) end

local function acquainted()
    s:face(s.ida, s.ben)
    f:send(s.ben, "offer 4")
    f:send(s.ida, "agree " .. s.ben.number)
end

-- Each deal prepares the world and returns who asks for what.
local deals = {}

function deals.shop()
    f:visit(s.ben, "shop")
    return trade(s.ben, "cart shop bank 3905 43210")
end

function deals.wire()
    acquainted()
    return trade(s.ben, "wire " .. s.ida.number .. " 700")
end

function deals.give()
    acquainted()
    return trade(s.ben, "give " .. s.ida.number .. " 700")
end

function deals.lay()
    s:change(s.ben, function(e) Kit.pack(e, {apple = 3}) end)
    return trade(s.ben, "lay worn 1")
end

function deals.lift()
    local pack
    s:change(s.ben, function(e) pack = Kit.pack(e, {apple = 3}) end)
    f:action(s.ben, "lay worn 1", "laid")
    return s.ben, "econ lift " .. pack.key
end

function deals.car()
    local dealer = Dealers.osttor
    at(s.ben, dealer)
    return trade(s.ben, ("car osttor 1 33 %d"):format(Dealers.price(dealer, 1)))
end

function deals.haul()
    local deed = own("osttor")
    local cents = Transfer.quote(Garages.osttor, Lots.civic)
    return trade(s.ben, ("haul civic %d %s"):format(cents, deed.plate))
end

function deals.redeem()
    local deed = own(Impound.id)
    world.deeds:impound(deed, "parken", false)
    at(s.ben, Impound)
    return trade(s.ben, ("redeem %d %s"):format(Impound.reasons.parken.fee, deed.plate))
end

function deals.fine()
    local ticket = sim.service.records.tickets:issue(s.ben.number, {raub = 1}, 0, "Mira", s.chief.number)
    return trade(s.ben, "fine " .. ticket.id)
end

local function search()
    s:face(s.officer, s.ben)
    s.ben.state.cuffs = 1
end

function deals.seize()
    search()
    return s.officer, "police seize " .. s.ben.id .. " pocket pistol"
end

function deals.giveback()
    search()
    s:accepted(s.officer, "seize " .. s.ben.id .. " pocket pistol")
    local entry = sim.service.police.exhibits.list[1]
    return s.officer, "file giveback " .. entry.id
end

-- A meal that is nearly over. Its end belongs to the step of the simulation.
function deals.drink()
    s:change(s.ben, function(e) e.thirst = 3000 end)
    f:action(s.ben, "use " .. Kit.at(s.ben.economy.pocket, "water"), "started")
    return s.ben, nil, function() Consume.step(sim.service, s.ben, 60) end
end

require("tests.faults.services")(deals, s, trade)
require("tests.faults.medicine")(deals, s, trade)

-- Nobody can use or remove a rented car whose tenant is gone. It would keep its bay.
local function manned(deal)
    for _, car in pairs(world.vehicles.list) do
        local tenant = car.keeper
        assert(not car.temporary or car.plate or tenant and sim.players[tenant.id] == tenant and tenant.rental == car,
            ("%s: car %d is left behind"):format(deal, car.id))
    end
end

-- The next change to a square writes all of it from memory, so that must match what is saved.
local function grounded()
    for name, cell in pairs(sim.service.ground.cells) do
        local lines = Cells.encode(cell, "")
        assert(lines == (f.store:read(name) or "ground1\n"), "A square differs from its record")
    end
end

-- No deal leaves money behind that the books do not know. The scene itself hands out some without a source. After an error
-- the audit has to read again what was about to be written.
local function booked()
    local ledger = sim.profiles.store
    for _ = 1, #ledger.names do ledger:audit() end
    local sum, complete = ledger:circulation()
    assert(complete and sum.cash + sum.bank + sum.till == Book.net(ledger:books().all), "The books differ from the money")
    return ledger:books().all.unknown or {0, 0}
end

-- Send the request of a deal over the connection and read what the server would know after a restart. A deal that
-- the simulation closes brings its step instead. An error in there ends the server after everything is saved.
local function play(name, number)
    reset()
    local player, message, step = deals[name]()
    for _, other in pairs(sim.players) do assert(sim.profiles:save(other)) end
    sim.tick = sim.tick + 60
    local before = Wealth.saved(f, field, s.car) .. Wealth.treatment(player)
    local came, went = unpack(booked())
    if message then host:push("data", player.id, Protocol.events, "app " .. message) end
    local log = Host.logged(function()
        interrupted(number, function()
            if message then server:poll(0) else server:attempt({step = step}, "step") end
        end)
    end)
    debug.sethook()
    assert(not log:find("private"), log)
    local gone = sim.players[player.id] == nil
    assert(gone == (host.closed[player.id] == 1) and gone == (message ~= nil and log ~= ""))
    local total, moments = calls, writes
    writes = {}
    sim:flush()
    grounded()
    local unknown = booked()
    assert(unknown[1] == came and unknown[2] == went, name .. " moved money without a source")
    manned(name)
    if not sim.players[player.id] then f:join(player.id, player.name) end
    return Wealth.saved(f, field, s.car) .. Wealth.treatment(player), before, total, moments
end

-- Every call around each moment of saving and a sample of all others.
local function points(total, moments)
    local list = {}
    for number = 1, total, math.ceil(total / 60) do list[#list + 1] = number end
    for _, moment in ipairs(moments) do
        for number = math.max(1, moment - 60), math.min(total, moment + 60) do list[#list + 1] = number end
    end
    return list
end

jit.off()
jit.flush()
local names = {}
for name in pairs(deals) do names[#names + 1] = name end
table.sort(names)
for _, name in ipairs(names) do
    local after, before, total, moments = play(name)
    assert(after ~= before, name .. " did nothing")
    local seen = {[before] = 0, [after] = 0}
    for _, number in ipairs(points(total, moments)) do
        local saved = play(name, number)
        assert(seen[saved], ("%s broke off at call %d of %d and left\n%s\ninstead of\n%s\nor\n%s"):format(
            name, number, total, saved, before, after))
        seen[saved] = seen[saved] + 1
    end
    assert(seen[before] > 0 and seen[after] > 0, name .. " never broke off on both sides of the deal")
end
jit.on()
s:close()
