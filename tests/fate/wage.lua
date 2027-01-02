-- The open wage waits under the name of the account. It ends with a death and goes on after starting over.
local Characters = require("games.linden.character.service")
local Holdings = require("tests.holdings")
local Lineage = require("games.linden.character.lineage")
local Payroll = require("games.linden.jobs.payroll")
local Scene = require("tests.fate.scene")
local s = Scene.new()

local function accounts() return s.sim.service.accounts end

local function owed(name)
    local wage = accounts():open(Payroll.city).wages[name]
    return wage and wage.sum or 0
end

-- Emil works for a while, and everything is on the disk.
local function work()
    local rank = s.sim.world.jobs.ranks[13]
    rank.pay = 2500
    s.patient.rank, s.patient.state.duty = rank, rank:dress()
    s.f:advance(100)
    assert(owed("Emil") > 0 and accounts():flush())
    s.patient.rank, s.patient.state.duty = nil, nil
    return owed("Emil")
end

local function register(action)
    s.patient.resetGranted = action == "reset"
    s.sim.tick = s.sim.tick + 10
    assert(Characters.request(s.sim, s.patient, ("%s 41 %s Mika Ost"):format(action, Holdings.basic(s.patient.state.look))))
    s.patient = s.sim.players[2]
end

local function die()
    s:shoot(s.patient)
    s:consent(s.patient)
    assert(s.patient.dead)
end

local function follow()
    s.patient = s.f:join(2, "Emil", true)
end

-- The wage of Nora is nobody else's business.
accounts():earn(Payroll.city, "Nora", "Nora West", 5000)
work()
die()
assert(owed("Emil") == 0 and owed("Nora") == 5000 and not s.f.store:read(Payroll.city):find("Emil", 1, true))
s:leave(s.patient)
follow()
register("start")
assert(Lineage.figure(s.patient) == "Emil:1" and owed("Emil") == 0)

-- Starting over keeps it, also after a death.
local sum = work()
register("reset")
assert(Lineage.figure(s.patient) == "Emil:2" and owed("Emil") == sum)

-- A disk that fails right after the death makes the wage wait for the next save, and nobody gets it meanwhile.
local write = s.f.store.write
function s.f.store:write(name, data) return name ~= Payroll.city and write(self, name, data) end
die()
assert(owed("Emil") == 0 and s.f.store:read(Payroll.city):find("Emil", 1, true))
s.f.store.write = write
assert(accounts():flush() and not s.f.store:read(Payroll.city):find("Emil", 1, true))

-- After a crash in between, the next visit strikes it.
s:leave(s.patient)
follow()
register("start")
work()
local before = s.f.store:read(Payroll.city)
die()
s.f.store:write(Payroll.city, before)
s:restart()
assert(owed("Emil") > 0)
follow()
assert(Lineage.figure(s.patient) == "Emil:4" and owed("Emil") == 0)
