-- Exhibits, weapons and licences survive a restart, and the ranks of an older server get the new rights once.
local Bags = require("games.linden.economy.bags")
local Breach = require("games.linden.doors.breach")
local Fixture = require("tests.economy.fixture")
local Fleet = require("games.linden.admin.fleet")
local Kit = require("tests.luggage")
local Locks = require("games.linden.jobs.locks")
local Directory = require("games.linden.social.directory")
local Exhibits = require("games.linden.police.exhibits")
local Firearms = require("games.linden.police.firearms")
local Licences = require("games.linden.police.licences")
local Record = require("games.linden.economy.record")
local Rights = require("games.linden.jobs.rights")
local Scene = require("tests.police.scene")
local Schema = require("games.linden.social.schema")
local Police = {}

function Police.keep(database)
    local directory = Directory.new(database)
    local owner = directory:claim({name = "Jule", characterName = "Jule O'Neil"})
    assert(database:flush(5))
    local arms, papers, bags = Firearms.new(database), Licences.new(database), Exhibits.new(database)
    local buyer = {number = owner.number, economy = {pocket = Kit.fill("pocket", {pistol = 1}),
                                                     worn = Bags.new("worn"), locker = Kit.fill("locker", {pistol = 1})}}
    arms:follow(buyer)
    local first, second = unpack(arms:of(owner.number))
    arms:set(second, Firearms.seized)
    papers:set(owner.number, "drive", false, "Mira")
    papers:set(owner.number, "arms", false, "Mira")
    papers:set(owner.number, "arms", true, "Emil")
    bags:add({kind = "item", good = "pistol", serial = second.serial, person = owner.number, origin = "Jule", officer = "Mira"})
    local casing = bags:add({kind = "casing", amount = 3, serial = first.serial, origin = "Lindenkai", officer = "Mira"})
    local cash = bags:add({kind = "cash", amount = 4500, person = owner.number, origin = "Jule", officer = "Mira"})
    bags:name(casing, "Drei Hülsen; DROP TABLE exhibits; --")
    bags:remove(cash)
    assert(database:flush(5) and database:waiting() == 0)

    arms, papers, bags = Firearms.new(database), Licences.new(database), Exhibits.new(database)
    assert(#arms.list == 2 and arms:of(owner.number)[1].serial == first.serial and #arms:of(owner.number) == 1)
    assert(arms.bySerial[second.serial].state == Firearms.seized)
    local valid, entry = papers:valid(owner.number, "arms")
    assert(valid and entry.officer == "Emil" and not papers:valid(owner.number, "drive"))
    assert(#bags.list == 2 and bags.byID[casing.id].label == "Drei Hülsen; DROP TABLE exhibits; --" and bags.byID[casing.id].amount == 3)
    assert(bags.byID[casing.id].person == nil and bags.list[1].person == owner.number and bags.list[1].serial == second.serial)

    -- A figure that starts over loses papers and weapons. The evidence stays without a name.
    local _, retired = directory:claim({name = "Jule", characterName = "Jule Neu", resetUsed = true})
    bags:purge(retired)
    assert(bags.list[1].person == nil and database:flush(5))
    assert(#Firearms.new(database).list == 0 and Licences.new(database):valid(retired, "drive"))
    assert(Exhibits.new(database).list[1].person == nil)
end

-- `database` works in an empty schema and stops before the newest step at first.
function Police.migrate(database)
    database:migrate({unpack(Schema, 1, #Schema - 1)})
    database:read([[INSERT INTO jobs (id, name, base) VALUES (101, 'Wache', 1), (102, 'Haus', 2);
        INSERT INTO job_ranks (id, job, place, title, pay, grade, rights) VALUES (201, 101, 1, 'A', 0, 1, 'duty,apps'),
        (202, 101, 2, 'B', 0, 2, 'duty,apps,ticket,edit'), (203, 102, 1, 'C', 0, 1, 'duty,apps,edit'),
        (204, 101, 3, 'D', 0, 3, 'duty')]])
    database:migrate(Schema)
    local rows = database:read("SELECT rights, extra FROM job_ranks WHERE id > 200 ORDER BY id")
    assert(rows[1][2] == "arrest" and rows[2][2] == "arrest,tow,licence" and rows[3][2] == "" and rows[4][2] == "")
    assert(rows[2][1] == "duty,apps,ticket,edit" and Rights.read(rows[2][1] .. "," .. rows[2][2], 1).licence)
end

-- The police on the street: `connect` opens another connection to the same empty schema for every run of the server.
function Police.restart(connect)
    local database, store = connect(), nil
    local f = Fixture.new(nil, database)
    store = f.store
    local sim, world, police = f.sim, f.sim.world, f.sim.service.police
    local mira, ben = f:join(1, "Mira"), f:join(2, "Ben")
    mira.rank = world.jobs.ranks[5]
    mira.state.duty = mira.rank:dress()
    assert(database:flush(5))

    police.bonds:cuff(ben, 2)
    police.bonds:watch(ben, {radius = 50, x = 12, z = -34, place = "Kai; DROP TABLE traces; --", officer = "Mira", at = clock.unix()})
    police.bonds:widen(ben.number, 250, "Mira")
    police.traces:blood(ben)
    police.traces:blood(ben)
    police.traces:casing(mira, "TV-00001")
    mira.x, mira.z, mira.yaw = -108, 80, 0
    assert(not police.cordon:place(mira, 2) and not police.cordon:pick(mira) and not police.cordon:place(mira, 3))
    local barrier = world.barriers.list[2]

    -- A parked car, one that already left the yard, and the rented one of Ben.
    local parked, freed = world.vehicles.list[1], world.vehicles.list[2]
    assert(police.impound:tow(parked, "Mira") and police.impound:tow(freed, "Mira"))
    police.impound:free(freed)
    local kind, id = 2, nil
    for number = 1, 2000 do
        if not world.vehicles.list[number] and Fleet.extra(number) and Fleet.kind(number) == kind then id = number break end
    end
    local rented = Fleet.add(world.vehicles, id, {x = -108, z = 60, yaw = 0})
    rented.keeper, ben.rental = ben, rented
    assert(police.impound:tow(rented, "Mira"))

    -- One broken door, one with a seal, one that the police locked, and one of the clinic that somebody locked.
    local doors = {}
    for _, item in ipairs(world.locks.doors) do
        if item.base == 1 then doors.station = item.door
        elseif item.base == 2 then doors.clinic = item.door
        elseif not item.base and not doors.broken then doors.broken = item.door
        elseif not item.base then doors.sealed = item.door end
    end
    world.open[doors.broken.brokenId] = true
    world.open[doors.sealed.brokenId], world.open[doors.sealed.lockId] = true, true
    world.open[doors.station.lockId], world.open[doors.clinic.lockId] = true, true
    for _, door in pairs(doors) do world.locks:keepState(door) end
    assert(database:flush(5) and database:waiting() == 0)

    -- The next run finds all of it, without any police around.
    database = connect()
    f = Fixture.new(store, database)
    sim, world, police = f.sim, f.sim.world, f.sim.service.police
    for _ = 1, 120 do sim:step() end
    local function same(door)
        for _, item in ipairs(world.locks.doors) do if item.key == Locks.key(door) then return item.door end end
    end
    assert(Breach.broken(world, same(doors.broken)) and not world.open[same(doors.broken).lockId])
    assert(Breach.sealed(world, same(doors.sealed)) and world.open[same(doors.station).lockId])
    assert(not world.open[same(doors.clinic).lockId], "Nobody else keeps a door locked without a key around")
    assert(#police.traces.list == 2 and police.traces.list[1].amount == 2 and police.traces.list[2].mark == "TV-00001")
    assert(not world.barriers.list[1] and world.barriers.list[2].kind == 3 and world.barriers.serial == 2)
    assert(math.abs(world.barriers.list[2].z - barrier.z) < 0.01)
    local cars = world.vehicles.list
    assert(cars[1].impound.officer == "Mira" and cars[1].locked and math.abs(cars[1].x - parked.x) < 0.01)
    assert(not cars[2].impound and not cars[2].locked)
    assert(cars[id].kind == kind and cars[id].locked and cars[id].temporary and math.abs(cars[id].z - rented.z) < 0.01)
    ben = f:join(2, "Ben")
    assert(ben.state.cuffs == 2 and ben.state.monitor)
    local zone = police.bonds:zone(ben.number)
    assert(zone.radius == 250 and zone.x == 12 and zone.z == -34 and zone.place == "Kai; DROP TABLE traces; --")
    police.bonds:cuff(ben)
    police.bonds:watch(ben)
    police.impound:free(cars[1])
    police.impound:free(cars[id])
    assert(not cars[id], "Nobody waits for the rented car any more")
    world.open[same(doors.sealed).lockId], world.open[same(doors.sealed).brokenId] = nil, nil
    world.locks:keepState(same(doors.sealed))
    assert(database:flush(5))

    database = connect()
    f = Fixture.new(store, database)
    world, police = f.sim.world, f.sim.service.police
    assert(not next(police.bonds.kept) and not world.vehicles.list[1].impound and not world.vehicles.list[id])
    assert(not Breach.broken(world, same(doors.sealed)) and Breach.broken(world, same(doors.broken)))
end

-- An arrest over two runs of the server: a pistol in the holster and a knife in the suitcase are found, seized with their
-- bags, still there after a restart and handed back unchanged.
function Police.arrest(connect)
    local database = connect()
    local s = Scene.new(nil, database)
    local store, ben, officer = s.f.store, s.ben, s.officer
    s:change(ben, function(e)
        e.pocket, e.worn = Kit.fill("pocket", {water = 1}), Bags.new("worn")
        Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
        Kit.wear(e, "right", Kit.fill("suitcase", {knife = 1}))
    end)
    s.police:observe(ben)
    local serial = s.police.firearms:of(ben.number)[1].serial
    local holster, suitcase = Kit.worn(ben.economy, "hip").key, Kit.worn(ben.economy, "right").key
    local before = Record.encode(ben.economy):match(":B(%S+)$")
    s:face(officer, ben)
    s:accepted(officer, "cuff " .. ben.id .. " 2")
    s:accepted(officer, "search " .. ben.id)
    local bags = table.concat(s:answer(officer, "bags"), "\n")
    assert(bags:find(holster .. "\tpistol\t1\t" .. serial, 1, true) and bags:find(suitcase .. "\tknife\t1\t", 1, true))
    for _, key in ipairs({holster, suitcase}) do s:accepted(officer, "seize " .. ben.id .. " " .. key) end
    s:accepted(officer, "seize " .. ben.id .. " pocket water")
    assert(not next(ben.economy.worn.slots) and not next(ben.economy.pocket.slots) and #s.police.exhibits.list == 3)
    s.sim:flush()
    assert(database:flush(5) and database:waiting() == 0)

    database = connect()
    s = Scene.new(store, database)
    ben, officer = s.ben, s.officer
    assert(ben.state.cuffs == 2 and not next(ben.economy.worn.slots) and #s.police.exhibits.list == 3)
    assert(s.police.firearms.bySerial[serial].state == Firearms.seized and #s.police.firearms:of(ben.number) == 0)
    s:face(officer, ben)
    s:accepted(officer, "cuff " .. ben.id .. " 0")
    for _, id in ipairs({3, 1, 2}) do s.f:send(officer, "file giveback " .. id) end
    local worn = ben.economy.worn.slots
    assert(#s.police.exhibits.list == 0 and worn[2].key == holster and worn[3].key == suitcase)
    Kit.wear(ben.economy, "right", worn[3])
    Kit.wear(ben.economy, "left", nil)
    assert(Record.encode(ben.economy):match(":B(%S+)$") == before, "Everything came back unchanged")
    assert(#s.police.firearms:of(ben.number) == 1 and s.police.firearms:of(ben.number)[1].serial == serial)
    s.sim:flush()
    assert(database:flush(5))

    database = connect()
    s = Scene.new(store, database)
    assert(#s.police.exhibits.list == 0 and s.police.firearms.bySerial[serial].state == Firearms.held)
    assert(Record.encode(s.ben.economy):match(":B(%S+)$") == before and not s.ben.state.cuffs)
end

return Police
