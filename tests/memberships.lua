-- One figure in several jobs: doors and cars of all of them, the duty in one, and leaders who never
-- learn about the other jobs of their people.
local Characters = require("games.linden.character.service")
local Chassis = require("games.linden.vehicles.chassis")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Hotline = require("games.linden.social.hotline")
local Locks = require("games.linden.jobs.locks")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local Own = require("games.linden.jobs.own")
local Rooms = require("games.linden.duty.rooms")
local Seating = require("games.linden.vehicles.seating")
local Shift = require("games.linden.jobs.shift")
local Studios = require("games.linden.tattoos.studios")
local reasons = require("games.linden.jobs.inbox").reasons
local f = Fixture.new()
local sim, world = f.sim, f.sim.world
local jobs, catalog, roster, locks = sim.service.jobs, world.jobs, world.roster, world.locks
local admin, chief, worker, plain = f:join(1, "Ada"), f:join(2, "Bea"), f:join(3, "Cem"), f:join(4, "Cleo")
admin.admin = {}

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

local function set(player, other, before, after)
    done(player, ("set %s %d %d"):format(other.number, before and before.id or 0, after and after.id or 0))
end

-- What the server does with a key of this player, and what it tells about it.
local function act(player, action)
    local accepted = Game.action(world, player, sim.players, action)
    sim.service:result(player, action, accepted)
    return accepted
end

local function enter(player, station)
    local spot = Rooms.center(station)
    player.x, player.z, player.state.floor = spot.x, spot.z, spot.floor
end

-- A club without duty and pay, and a cab company beside the workshop.
done(admin, "create 0 Moorwölfe")
done(admin, "create 0 Klint Cabs")
local workshop, club, cabs = catalog.list[3], catalog.list[4], catalog.list[5]
local function rank(job, title, pay, rights)
    done(admin, ("rank %d %d 0\t%s\t%d\t1\t%s"):format(job.id, job.revision, title, pay, rights))
    return job.ranks[#job.ranks]
end
local wolf, alpha = rank(club, "Wolf", 0, "doors,cars"), rank(club, "Präsidentin", 0, "doors,cars,lead")
local driver = rank(cabs, "Fahrer", 4000, "duty,doors,cars,hotline")
local mechanic = catalog.ranks[13]
done(admin, ("rank %d %d %d\tMechaniker\t2500\t3\tduty,doors,cars,hotline,apps"):format(workshop.id, workshop.revision, mechanic.id))
set(admin, chief, nil, alpha)
set(admin, worker, nil, mechanic)

-- Everything that reaches the leader while she hires somebody reads the same, whether that person works elsewhere or not.
local function told(action)
    local first = #f.sent + 1
    action()
    local list = {}
    for i = first, #f.sent do if f.sent[i][1] == chief.id then list[#list + 1] = f.sent[i][2] end end
    return table.concat(list, "\n")
end

local function anonymous(text, person)
    return (text:gsub(person.number, "NUMBER"):gsub(person.characterName, "NAME"):gsub(person.characterName:lower(), "NAME"))
end

local function hire(person)
    return anonymous(told(function()
        ask(chief, "find 4 " .. person.characterName:lower())
        ask(chief, "find 4 " .. person.number)
        ask(chief, "person " .. person.number)
        set(chief, person, nil, wolf)
        ask(chief, "people 4")
        ask(chief, "person " .. person.number)
        set(chief, person, wolf, nil)
        jobs:update()
    end), person)
end

jobs:update()
enter(worker, 3)
assert(act(worker, "duty") and worker.rank == mechanic)
local employed, unemployed = hire(worker), hire(plain)
assert(employed == unemployed, "The leader learned something:\n" .. employed .. "\n\n" .. unemployed)
assert(not employed:find("Werkstatt") and not employed:find("Mechaniker"))
refused(chief, "people 3", "rights")
refused(chief, "find 3 cem", "rights")
refused(chief, "find 0 cem", "rights")
refused(chief, ("set %s %d 0"):format(worker.number, mechanic.id), "rights")
refused(chief, ("set %s %d %d"):format(worker.number, mechanic.id, wolf.id), "invalid")
refused(chief, "log 3 999999999", "rights")

-- A shift in plain clothes is nothing that the others can see. Its owner knows it.
local state = Game.state.decode(Game.state.encode(worker.state))
assert(not state.duty and worker.state.duty == 11)
local view = {me = {state = state}, inbox = inbox(worker)}
assert(Own.working(view) and Own.may(view, "apps") and Own.base(view) == 3 and Game.radio.channel(view.me, view.inbox) == 3)
assert(not Own.working({me = {state = {}}, inbox = inbox(chief)}))

-- The server team sees every job of a person.
set(chief, worker, nil, wolf)
assert(ask(admin, "person " .. worker.number) == nil)
local rows = inbox(admin).jobs.answers["person " .. worker.number].rows
assert(#rows == 2 and rows[1][3] == "Werkstatt" and rows[2][3] == "Moorwölfe")
assert(ask(admin, "find 0 cem") == nil and inbox(admin).jobs.answers["find 0 cem"].rows[1][6] == "2")

-- The mechanic opens the doors of both, but only works and talks for the workshop.
local own, other, police
for _, item in ipairs(locks.doors) do
    if item.base == 3 then own = own or item.door end
    if not item.base then other = other or item.door end
    if item.base == 1 then police = police or item.door end
end
locks:keep({key = Locks.key(other), job = club.id, lowest = 0, name = "Clubhaus"})
jobs:renew(club)
assert(locks:may(worker, own) and locks:may(worker, other) and not locks:may(worker, police))
assert(not locks:may(chief, own) and locks:may(chief, other))
local home = inbox(worker)
assert(home.job.name == "Werkstatt" and home.job.duty and home.job.doors[own.id] and home.job.doors[other.id])
assert(#home.others == 1 and home.others[1].name == "Moorwölfe" and not home.others[1].duty)
assert(Shift.desk(worker) == 3 and Game.radio.channel(worker) == 3 and Shift.may(worker, "apps"))
assert(ask(chief, "people 4") == nil)
for _, row in ipairs(inbox(chief).jobs.answers["people 4"].rows) do
    assert(row[1] ~= worker.number or row[3] == "1", "On duty for somebody else looks like being here")
end

-- Nobody begins a second shift, and a club without that right offers none.
assert(not act(worker, "duty:4") and not act(chief, "duty:4") and not act(chief, "duty") and worker.rank == mechanic)
set(admin, worker, nil, driver)
assert(not act(worker, "duty:5") and worker.rank == mechanic)

-- Leaving or losing one job keeps everything of the others, also during the shift.
f:send(worker, "desk 1")
assert(Hotline.desk(worker) == 3)
set(chief, worker, wolf, nil)
assert(worker.state.duty and Hotline.desk(worker) == 3 and locks:may(worker, own) and not locks:may(worker, other))
assert(not home.job.doors[other.id] and home.job.doors[own.id])
set(chief, worker, nil, wolf)
done(worker, "quit 3")
jobs:update()
sim.service.hotline:update()
assert(not worker.state.duty and not worker.hotline and not locks:may(worker, own) and locks:may(worker, other))
assert(worker.rank == wolf and not Own.working({me = worker, inbox = home}))
refused(worker, "quit 3", "gone")
refused(worker, "quit x", "gone")

-- On duty for the cabs the radio and the hotline follow.
set(admin, worker, nil, mechanic)
worker.state.floor = 0
worker.x, worker.z = admin.x, admin.z
assert(act(worker, "duty:5") and worker.rank == driver)
assert(home.alert.title:find("Klint Cabs", 1, true), "The notice names the job of the shift")
assert(Studios.ready(worker) and Studios.ready({state = Game.state.decode(Game.state.encode(worker.state))}))
assert(Shift.desk(worker) == 5 and Game.radio.channel(worker) == 5 and not Shift.may(worker, "apps"))
assert(home.job.id == 5 and home.job.duty and #home.others == 2)
assert(act(worker, "duty") and not worker.state.duty and worker.rank == wolf)
assert(home.alert.title == "Dienst beendet" and home.job.id == club.id)

-- In the locker room the station comes first, everywhere else the job without one.
enter(worker, 3)
assert(act(worker, "duty") and worker.rank == mechanic and act(worker, "duty"))
assert(act(worker, "duty:5") and worker.rank == driver and act(worker, "duty:5"))

-- A car stays with its job. Losing another one does not take the wheel away.
local function car(job) return {job = job.id} end
assert(Shift.drives(car(club), worker) and Shift.drives(car(cabs), worker) and not Shift.drives({station = 2}, worker))
done(admin, "car 5 1 0")
done(admin, "car 4 2 0")
refused(worker, "take 4 1", "rights")
refused(worker, "take 2 1", "rights")
refused(worker, "take 5 1", "far")

-- An ambulance belongs to the clinics, also after it has lain on its roof. Losing the last right to it frees the wheel.
local ambulance
for _, item in pairs(world.vehicles.list) do if item.station == 2 then ambulance = item end end
local medic = catalog.ranks[7]
set(admin, worker, nil, medic)
Tumble.start(ambulance, 0, 0, 0, 0, 0)
ambulance.base = ambulance.y
Tumble.stop(ambulance)
assert(Shift.drives(ambulance, worker) and not Shift.drives(ambulance, plain), "Anybody takes an ambulance that tipped over")
local door = Seating.door(ambulance, 1)
worker.x, worker.z = Chassis.point(ambulance, door.x + 0.47 * door.side, door.z)
worker.state.floor = 0
world.occupants:update(worker)
assert(world.vehicles:use(worker, sim.players) and ambulance.driver == worker.id)
set(admin, worker, medic, catalog.ranks[8])
assert(ambulance.driver == worker.id, "Another rank with the right keeps the wheel")
set(admin, worker, catalog.ranks[8], nil)
assert(not ambulance.driver and not worker.state.car, "Somebody without a right goes on driving the ambulance")
enter(worker, 3)

-- Losing a job with a uniform ends that shift and nothing else.
local officer = catalog.ranks[2]
set(admin, worker, nil, officer)
enter(worker, 1)
assert(locks:may(worker, police) and act(worker, "duty") and worker.state.duty == 2)
set(admin, worker, officer, nil)
assert(not worker.state.duty and not locks:may(worker, police) and locks:may(worker, other) and locks:may(worker, own))

-- The previous server leaves the shift of an extra job behind. It ends at the next login if the clothes say otherwise.
local nurse = catalog.ranks[7]
set(admin, plain, nil, officer)
set(admin, plain, nil, nurse)
plain.state.duty, plain.state.vest, plain.rank, plain.others = 2, 2, nil, nil
roster.shifts["Cleo:0"] = {job = 2, desk = 2}
roster:check(plain)
assert(plain.state.duty == 2 and plain.state.vest == 2 and plain.rank == officer and roster.shifts["Cleo:0"].job == 1)
plain.state.duty, plain.state.vest, plain.rank = nil, nil, nil
roster.shifts["Cleo:0"] = {job = 2, desk = 2}
roster:check(plain)
assert(not plain.state.duty and not roster.shifts["Cleo:0"])
set(admin, plain, officer, nil)
set(admin, plain, nurse, nil)

-- A leader of two jobs manages both, and whoever rests in one does not.
set(admin, chief, nil, catalog.ranks[15])
assert(roster.list["Cem:0"] == wolf and ask(chief, "person " .. worker.number) == nil)
rows = inbox(chief).jobs.answers["person " .. worker.number].rows
assert(#rows == 2 and rows[1][3] == "Werkstatt" and rows[2][3] == "Moorwölfe", "The order tells which job comes first")
set(chief, worker, mechanic, catalog.ranks[14])
set(chief, worker, wolf, nil)

-- Dissolving a job and a new figure.
set(admin, worker, driver, nil)
done(admin, ("drop 4 %d"):format(club.revision))
assert(chief.rank == catalog.ranks[15] and #chief.others == 0 and not roster:rank("Bea:0", club))
set(admin, worker, nil, driver)
worker.resetGranted = true
local old = worker.number
assert(Characters.request(sim, worker, "reset 30 " .. Holdings.basic(worker.state.look) .. " Cem Ost") == "reset")
worker = sim.players[worker.id]
assert(worker.number ~= old and not worker.rank and #roster:ranks("Cem:0") == 0 and not next(roster.extras["Cem:0"]))

-- Leaders read the log, so it names figures and never an account. Who is unknown has no name there.
roster:assign("Pseudonym:0", mechanic, "Dana", {name = "Ada", account = "Ada"})
done(admin, ("set Pseudonym:0 %d 0"):format(mechanic.id))
local entries = catalog.register.list
assert(entries[#entries].subject == "Figur ohne Namen" and entries[#entries - 2].subject == "Cem West")
print("PASS memberships | doors, cars, one shift, radio, hotline, leaving and silence towards leaders")
