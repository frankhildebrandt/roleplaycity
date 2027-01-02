-- The jobs on the server: roles, ranks and rights, people, doors, the car pool, the hotline, pay and the log.
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Money = require("games.linden.economy.money")
local Access = require("games.linden.klint.kcpd.access")
local Locks = require("games.linden.jobs.locks")
local Computers = require("games.linden.duty.computers")
local Hands = require("games.linden.jobs.hands")
local reasons = require("games.linden.jobs.inbox").reasons
local f = Fixture.new()
local sim, world = f.sim, f.sim.world
local jobs, catalog, roster = sim.service.jobs, world.jobs, world.roster
local admin, boss, worker, guest = f:join(1, "Ada"), f:join(2, "Bea"), f:join(3, "Cem"), f:join(4, "Dirk")
admin.admin = {}
jobs:update()

local function inbox(player) return f.inbox[player.id] end

local function ask(player, message)
    inbox(player).jobs.reply = nil
    f:send(player, "jobs " .. message)
    local reply = inbox(player).jobs.reply
    return reply and (reply.reason or "done")
end

local function done(player, message)
    local answer = ask(player, message)
    assert(answer == "done", message .. " was answered with " .. tostring(answer))
end

local function refused(player, message, reason)
    local answer = ask(player, message)
    assert(answer == reasons[reason], message .. " was answered with " .. tostring(answer))
end

local function answer(player, place)
    assert(ask(player, place) == nil, place)
    return assert(inbox(player).jobs.answers[place], place)
end

-- Who sees the app at all.
assert(inbox(admin).jobs.role == "admin" and not inbox(guest).jobs.role and not inbox(guest).job)
refused(guest, "list", "rights")
refused(guest, "create 0 Bande", "rights")
assert(#answer(admin, "list").rows == 3)

-- The server team creates a job, whose ranks have their own rights.
refused(admin, "create 0 polizei", "taken")
refused(admin, "create 0  ", "invalid")
done(admin, "create 0 Klint Cabs")
local cabs = catalog:sorted()[4]
assert(cabs.name == "Klint Cabs" and #cabs.ranks == 1 and cabs.id == 4)
local function rank(id, title, pay, rights)
    return ("rank %d %d %d\t%s\t%d\t1\t%s"):format(cabs.id, cabs.revision, id, title, pay, rights)
end
done(admin, rank(0, "Fahrer", 2500, "duty,cars,hotline"))
done(admin, rank(0, "Chefin", 5000, "duty,doors,cars,hotline,lead,log,ticket"))
local member, driver, chief = unpack(cabs.ranks)
assert(chief.title == "Chefin" and chief:may("lead") and not chief:may("ticket"), "Only the police writes fines")
refused(admin, ("rank %d %d 0\tX\t0\t1\tduty"):format(cabs.id, cabs.revision - 1), "changed")
refused(admin, rank(0, "X", 1000001, ""), "invalid")
refused(admin, rank(0, "X", 0, "fly"), "invalid")
refused(admin, rank(0, "", 0, ""), "invalid")
refused(admin, rank(1, "X", 0, ""), "gone")

-- The server team appoints, a leader hires and moves people below the own rank.
local function set(player, other, before, after)
    return ("set %s %d %d"):format(other.number, before and before.id or 0, after and after.id or 0)
end
done(admin, set(admin, boss, nil, chief))
assert(boss.rank == chief and inbox(boss).job.name == "Klint Cabs" and inbox(boss).job.rights.lead)
jobs:update()
assert(inbox(boss).jobs.role == "leader")
refused(boss, set(boss, worker, nil, chief), "rights")
refused(boss, set(boss, worker, nil, catalog.ranks[1]), "rights")
done(boss, set(boss, worker, nil, member))
refused(boss, set(boss, worker, nil, driver), "changed")
done(boss, set(boss, worker, member, driver))
refused(worker, set(worker, guest, nil, member), "rights")
refused(boss, "list", "rights")
refused(boss, rank(driver.id, "Fahrer", 9999, "duty"), "rights")
done(admin, set(admin, guest, nil, catalog.ranks[2]))
refused(boss, set(boss, guest, catalog.ranks[2], member), "invalid")
assert(#answer(boss, "people " .. cabs.id).rows == 2 and answer(boss, "people " .. cabs.id).rows[1][5] == "Bea West")
refused(boss, "people 1", "rights")
local row = answer(boss, "find 4 dirk").rows[1]
assert(row[2] == "0" and row[4] == "" and row[6] == "" and #answer(boss, "find 4 di").rows == 0)
assert(#answer(boss, "person " .. guest.number).rows == 0, "A leader does not learn where others work")

-- One without a station begins the duty anywhere. Off duty the job still opens doors, but not the apps.
assert(Game.action(world, worker, sim.players, "duty") and worker.state.duty == 11)
assert(not Game.action(world, guest, sim.players, "duty"), "The police changes in its locker room")

-- Every station owns the doors of its building, the server team hands out all others.
local locks = world.locks
local cell, public
for _, item in ipairs(locks.doors) do
    if item.base == 1 and not cell then cell = item.door end
    if not item.base and not public then public = item.door end
end
assert(cell and public and locks:may(guest, cell) and not locks:may(boss, cell) and not locks:may(guest, public))
local function stand(player, door) player.x, player.z, player.state.floor = door.x, door.z + 0.6, door.floor or 0 end
stand(admin, public)
local door = assert(Access.door(world, admin))
done(admin, "door " .. cabs.id)
refused(admin, "door " .. cabs.id, "same")
refused(admin, "door 1", "owned")
assert(locks:may(boss, door) and not locks:may(worker, door) and inbox(boss).job.doors[door.id])
stand(boss, public)
stand(guest, public)
assert(select(2, Hands.at(world, boss, inbox(boss))) == door and not Hands.at(world, guest, inbox(guest)))
assert(not Game.action(world, guest, sim.players, "lock") and Game.action(world, boss, sim.players, "lock"))
assert(world.open[door.lockId])

-- The flats of Klint keep their own locks for their tenants.
local Homes = require("games.linden.klint.homes.stock")
Homes.all()
local flat = assert(Homes.units["ashbank-chain-36/3a"])
for _, item in ipairs(require("games.linden.klint.homes.storeys").get(world.objects, flat.building, flat.level).doors) do
    if item.unit == flat and item.style == "flat" then
        local side = item.swing > 0 and -1 or 1
        admin.x, admin.z, admin.state.floor = item.x + side * item.sin, item.z + side * item.cos, item.floor
        assert(item.lockId and Levels.view(world, item.floor):nearDoor(admin, 2.5) == item)
    end
end
refused(admin, "door " .. cabs.id, "door")

-- A door can ask for a lowest rank. It never stays locked without anybody who could open it.
done(admin, rank(driver.id, "Fahrer", 2500, "duty,cars,hotline,doors"))
assert(locks:may(worker, door))
done(admin, ("lowest %d %d %s"):format(cabs.id, chief.id, Locks.key(door)))
assert(locks:may(boss, door) and not locks:may(worker, door))
jobs:update()
assert(world.open[door.lockId])
done(admin, set(admin, boss, chief, nil))
jobs:update()
assert(not world.open[door.lockId] and not inbox(boss).job and not inbox(boss).jobs.role)
done(admin, set(admin, boss, nil, chief))

-- The pool: models with a lowest rank and bays in the open.
local Fleet = require("games.linden.admin.fleet")
local function open()
    for x = -60, 60, 4 do
        for z = -60, 60, 4 do if Fleet.clear(world, 1, {x = x, z = z, yaw = 0}) then return x, z end end
    end
end
admin.x, admin.z = open()
admin.yaw, admin.state.floor = 0, 0
done(admin, "bay " .. cabs.id)
done(admin, ("car %d 1 %d"):format(cabs.id, driver.id))
refused(admin, ("car %d 1 %d"):format(cabs.id, driver.id), "same")
refused(admin, ("car %d 1 1"):format(cabs.id), "invalid")
worker.x, worker.z, worker.state.floor = admin.x + 200, admin.z, 0
refused(worker, "take 4 1", "far")
worker.x, worker.z = admin.x + 12, admin.z
refused(worker, "take 4 2", "rights")
refused(worker, "take 1 1", "rights")
refused(worker, "take 4 1", "full")
admin.x = admin.x + 30
world.occupants:update(admin)
done(worker, "take 4 1")
local car = assert(worker.jobCar)
assert(car.job == cabs.id and answer(worker, "pool 4").head[2] == tostring(car.id))
refused(worker, "take 4 1", "active")
local Chassis = require("games.linden.vehicles.chassis")
local function board(player)
    player.x, player.z = Chassis.point(car, -(car.spec.halfWidth + 0.6), 0)
    player.state.floor, player.state.activity = 0, nil
    return world.vehicles:use(player, sim.players) and car.driver == player.id
end
assert(not board(guest) and not guest.state.car, "The police does not drive the cars of another job")
assert(board(worker))
done(admin, rank(driver.id, "Fahrer", 2500, "duty,hotline"))
assert(not worker.jobCar and not worker.state.car and not world.vehicles.list[car.id], "Revoking access returns the car")
done(admin, rank(driver.id, "Fahrer", 2500, "duty,cars,hotline,doors"))
worker.x, worker.z = admin.x - 18, admin.z
world.occupants:update(worker)
done(worker, "take 4 1")
car = assert(worker.jobCar)
assert(board(worker))
refused(worker, "back", "park")
assert(world.vehicles:use(worker, sim.players))
worker.x = worker.x + 20
world.occupants:update(worker)
assert(board(boss))
done(admin, set(admin, boss, chief, nil))
assert(not boss.state.car and not car.driver and worker.jobCar == car, "A colleague's car stays with its owner")
done(admin, set(admin, boss, nil, chief))
assert(board(boss))
done(admin, set(admin, worker, driver, nil))
assert(boss.jobCar == car and not worker.jobCar, "The colleague at the wheel keeps the car")
assert(world.vehicles:use(boss, sim.players))
done(boss, "back")
assert(not boss.jobCar and not world.vehicles.list[car.id])
done(admin, set(admin, worker, nil, driver))

-- The hotline has the name of the job. Signing on needs the duty and the right.
assert(not worker.state.duty)
f:send(worker, "desk 1")
assert(not inbox(worker).hotline)
assert(Game.action(world, worker, sim.players, "duty"))
f:send(worker, "desk 1")
f:send(guest, "cases")
local line = inbox(guest).lines[4]
assert(line.number == cabs.id and line.name == "Klint Cabs" and line.count == 1 and inbox(worker).hotline)
f:send(guest, "ring " .. cabs.id)
assert(guest.call and worker.call and inbox(worker).alert.title == "Hotline Klint Cabs")
f:send(worker, "hang " .. worker.call.key)

-- Whoever asks for help learns that somebody comes, but not who. The colleagues at the hotline see the name.
f:send(guest, ("alarm %d Hilfe"):format(cabs.id))
f:send(worker, "take " .. inbox(worker).cases[1].id)
assert(inbox(worker).cases[1].helper == worker.characterName)
assert(inbox(guest).alert.title == "Klint Cabs" and inbox(guest).alert.detail == "Hilfe ist unterwegs")
for _, message in ipairs(f.sent) do
    assert(message[1] ~= guest.id or not message[2]:find("^case") or not message[2]:find(worker.characterName, 1, true), message[2])
end

-- The wage for the time on duty comes on top of the basic pay.
worker.economy.online = 0
f:advance(720)
assert(Game.action(world, worker, sim.players, "duty") and not worker.state.duty)
local before = worker.economy.bank
worker.economy.online, inbox(worker).credit = Money.interval - 1, nil
f:advance(2)
assert(worker.economy.bank == before + Money.salary + 1000 and inbox(worker).credit.amount == Money.salary + 1000)

-- Two jobs in plain clothes share an outfit but not a shift.
assert(Game.action(world, worker, sim.players, "duty"))
done(admin, set(admin, worker, nil, catalog.ranks[11]))
assert(worker.state.duty == 11 and worker.rank == driver, "Another job does not end the shift")
done(admin, set(admin, worker, driver, nil))
assert(not worker.state.duty and not Game.action(world, worker, sim.players, "duty"), "The workshop needs its locker")
done(admin, set(admin, worker, catalog.ranks[11], nil))
done(admin, set(admin, worker, nil, driver))
assert(not worker.state.duty and Game.action(world, worker, sim.players, "duty"))
done(admin, set(admin, worker, driver, chief))
assert(worker.state.duty == 11, "Promoting a colleague in the same station keeps the shift")
done(admin, set(admin, worker, chief, driver))
done(admin, rank(driver.id, "Fahrer", 2500, "cars,hotline,doors"))
assert(not worker.state.duty and not Game.action(world, worker, sim.players, "duty"))
done(admin, rank(driver.id, "Fahrer", 2500, "duty,cars,hotline,doors"))
assert(not worker.state.duty and Game.action(world, worker, sim.players, "duty"))

-- The duty computers belong to the station whose building they stand in.
world.roster:check(guest)
local site = require("games.linden.klint.kcpd.site")
guest.x, guest.z, guest.state.floor, guest.state.duty = 635.4, 11994.9, 0, guest.rank:dress()
assert(site.inside(guest.x, guest.z) and Computers.near(world, guest) == 1 and Hands.at(world, guest, inbox(guest)) == "computer")
guest.state.duty = nil
assert(Hands.at(world, guest, inbox(guest)) ~= "computer")
local clinic, screens = require("games.linden.klint.hospital.site"), 0
for _, item in ipairs(world.objects.all) do
    local id = item.shape and item.shape.id
    if (id == "krankenhaus_bildschirm_en" or id == "klint_laptop") and clinic.inside(item.x, item.z) then
        screens = screens + 1
        local found
        for floor = 0, 5 do found = found or Computers.near(world, {x = item.x, z = item.z, state = {floor = floor}}) end
        assert(found == 2, "A computer of the medical center stays dark")
    end
end
assert(screens > 12)
guest.x, guest.z, guest.state.floor = 520, 11994.2, 0
assert(not Computers.near(world, guest), "The town hall is no station")

-- Ranks move and go. Doors and cars then ask for the next one, and a rank with people stays.
done(admin, ("move %d %d %d 1"):format(cabs.id, cabs.revision, member.id))
assert(cabs.ranks[1] == driver and cabs.ranks[2] == member)
refused(admin, ("cut %d %d %d"):format(cabs.id, cabs.revision, driver.id), "used")
done(admin, ("lowest %d %d %s"):format(cabs.id, member.id, Locks.key(door)))
done(admin, ("cut %d %d %d"):format(cabs.id, cabs.revision, member.id))
assert(#cabs.ranks == 2 and locks.entries[Locks.key(door)].lowest == chief.id)

-- With another station a rank loses the rights that belong to the old one. The three stations keep theirs.
refused(admin, "rename 1 0 2 Polizei", "invalid")
done(admin, ("rename %d %d 3 Klint Garage"):format(cabs.id, cabs.revision))
assert(not worker.state.duty, "Moving the entire job to a different station ends the shift")
assert(inbox(boss).job.name == "Klint Garage" and inbox(boss).job.base == 3 and boss.rank:desk() == 3)

-- The log knows who did what. A leader reads the own job without the accounts.
local all = answer(admin, "log 0 999999999").rows
local own = answer(boss, "log " .. cabs.id .. " 999999999").rows
assert(#all > #own and #own > 5)
for _, entry in ipairs(own) do assert(entry[4] == "" and entry[7] == "") end
refused(boss, "log 0 999999999", "rights")
refused(worker, "log " .. cabs.id .. " 999999999", "rights")

-- A dropped job leaves nothing behind.
refused(admin, "drop 1 0", "invalid")
done(admin, ("drop %d %d"):format(cabs.id, cabs.revision))
assert(not boss.rank and not worker.rank and not catalog.list[cabs.id] and not next(locks.entries))
assert(#world.pool.cars == 0 and #world.pool.places == 0 and not catalog.ranks[chief.id])
done(admin, "create 0 Neu")
assert(catalog:sorted()[4].id > cabs.id, "The log of the old job must not turn up in a new one")

-- A figure that starts over has no job.
roster:check(guest)
assert(guest.rank)
guest.resetUsed = true
jobs:retire(guest)
roster:check(guest)
assert(not guest.rank and not roster.list["Dirk:0"])
print("PASS jobs | roles, ranks, people, doors, pool, hotline, pay, computers, log and removal")
