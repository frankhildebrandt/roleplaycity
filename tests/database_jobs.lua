-- Jobs, ranks, people, doors, the car pool and the log survive a restart.
local Catalog = require("games.linden.jobs.catalog")
local Locks = require("games.linden.jobs.locks")
local Pool = require("games.linden.jobs.pool")
local Roster = require("games.linden.jobs.roster")
local Duty = require("games.linden.duty")
local Rights = require("games.linden.jobs.rights")
local by = {name = "Ada O'Neil", account = "Ada"}

local function start(database, path)
    local jobs = Catalog.new()
    local self = {jobs = jobs, roster = Roster.new(jobs, path), pool = Pool.new({}, jobs)}
    self.locks = setmetatable({jobs = jobs, entries = {}, doors = {}}, Locks)
    self.roster:load(database)
    self.locks:load(database)
    self.pool:load(database)
    self.roster:adopt()
    return self
end

return function(database)
    local path = os.tmpname()
    local file = assert(io.open(path, "wb"))
    assert(file:write("Mira:0 polizei 3\n") and file:close())
    local run = start(database, path)
    assert(#run.jobs:sorted() == 3 and #run.jobs.list[2].ranks == 5 and run.roster.list["Mira:0"].title == "Kommissar")
    local cabs = run.jobs:create("Klint Cabs", 0, by)
    local chief = run.jobs:saveRank(cabs, nil, {title = "Chefin", pay = 5000, grade = 1, rights = Rights.read("duty,lead", 0)}, by)
    run.jobs:move(chief, -1, by)
    run.roster:assign("Emil:0", chief, "Emil", by)
    run.roster:dismiss("Mira:0", run.jobs.list[1], "Mira", by)
    local worker = {name = "Emil", x = 0, z = 0, state = {}}
    run.roster:check(worker)
    assert(Duty.toggle(run, worker, "duty") and worker.state.duty == 11)
    run.locks:keep({key = "0 1.0 2.0", job = cabs.id, lowest = chief.id, name = "Seestraße"})
    run.pool:keep({job = cabs.id, kind = 2, lowest = 0})
    local bay = run.pool:open(cabs, {x = 1.25, z = -2.5, yaw = 0.5, name = "Kai"})
    assert(database:flush(5))

    -- The file no longer brings anybody back who was dismissed meanwhile.
    local again = start(database, path)
    local job = again.jobs.list[cabs.id]
    assert(job.name == "Klint Cabs" and job.ranks[1].title == "Chefin" and job.ranks[1].pay == 5000 and job.ranks[1]:may("lead"))
    assert(again.roster.list["Emil:0"] == job.ranks[1] and not again.roster.list["Mira:0"])
    assert(again.locks.entries["0 1.0 2.0"].lowest == chief.id and again.pool:model(job, 2))
    local kept = again.pool:bays(job)[1]
    assert(kept.id == bay.id and kept.x == 1.25 and kept.yaw == 0.5 and kept.name == "Kai")
    assert(#again.jobs.register.list == #run.jobs.register.list and again.jobs.register.list[2].name == "Ada O'Neil")

    -- A shift follows the same membership through a restart, never an old station or a revoked right.
    local back = {name = "Emil", x = 0, z = 0, state = {}}
    again.roster:check(back)
    assert(back.state.duty == 11 and back.rank == job.ranks[1])
    assert(Duty.toggle(again, back, "duty") and not back.state.duty)
    assert(database:flush(5))
    local away = start(database, path)
    away.roster:check(back)
    assert(not back.state.duty)
    assert(Duty.toggle(away, back, "duty"))
    local moved = away.jobs.list[cabs.id]
    away.jobs:rename(moved, "Klint Garage", 3, by)
    away.roster:renew(moved)
    away.jobs:rename(moved, "Klint Cabs", 0, by)
    assert(database:flush(5))
    local returned = start(database, path)
    returned.roster:check(back)
    assert(not back.state.duty)
    returned.jobs:remove(returned.jobs.list[cabs.id], by)
    assert(database:flush(5))
    local last = start(database, path)
    assert(not last.jobs.list[cabs.id] and not next(last.roster.list) and not next(last.locks.entries) and #last.pool.places == 0)
    os.remove(path)
end
