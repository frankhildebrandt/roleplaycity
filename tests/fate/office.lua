-- Only the project leadership decides about the flag, always with a reason, and everything is in the log.
local Permissions = require("engine.permissions")
local Scene = require("tests.fate.scene")
local s = Scene.new()
local p, q, boss, f = s.helper, s.patient, s.boss, s.f
local register, flag = s.sim.service.fates.register, "flag " .. q.number .. " "

for _, role in ipairs({"team", "support", "moderation", "development", "whitelist", "reset"}) do
    assert(not Permissions.allows({teamRoles = {[role] = true}}, "permadeath"), role)
    p.teamRoles = {[role] = true}
    for _, request in ipairs({flag .. "Grund", "lift " .. q.number .. " Grund", "find", "log 0"}) do
        s:fate(p, request)
        assert(s:heard(p, "fate") == "refused rights", request)
    end
end
p.teamRoles = nil
s:fate(p, flag .. "Grund")
assert(s:heard(p, "fate") == "refused rights" and #register.list == 0)

-- What is missing or wrong changes nothing.
for request, reason in pairs({[flag .. " "] = "reason", [flag .. ("x"):rep(161)] = "reason", ["flag " .. q.number] = "gone",
    ["flag 1 Grund"] = "gone", ["lift " .. q.number .. " Grund"] = "changed", ["log x"] = "invalid", ["find \1"] = "invalid"}) do
    s:fate(boss, request)
    assert(s:heard(boss, "fate") == "refused " .. reason, request .. " got " .. s:heard(boss, "fate"))
end
assert(#register.list == 0 and not s:heard(q, "fate"))

-- The longest reason in umlauts fits into one message.
local reason = ("ü"):rep(160)
s:fate(boss, flag .. reason)
assert(s:heard(boss, "fate") == "done flagged" and s:heard(q, "fate") == "flag 1")
local entry = register:flag("Emil:0")
assert(entry.reason == reason and entry.author == "Ada West" and entry.account == "Ada" and entry.at > 1e9)
s:fate(boss, flag .. "Noch einmal")
assert(s:heard(boss, "fate") == "refused changed" and #register.list == 1)

-- The client reads the list, flagged figures first, and the log.
local inbox = f.inbox[3]
s:fate(boss, "find ")
assert(inbox.figures.request == "" and inbox.figures.count == 3 and inbox.figures.rows[1].name == "Emil West")
local first = inbox.figures.rows[1]
assert(first.state == 1 and first.here and first.reason == reason and first.author == "Ada West" and first.account == "Emil"
    and first.number == q.number and inbox.figures.rows[2].state == 0)
s:fate(boss, "find nor")
assert(inbox.figures.count == 1 and inbox.figures.rows[1].name == "Nora West")
s:fate(boss, "find " .. q.number)
assert(inbox.figures.count == 1 and inbox.figures.rows[1].name == "Emil West")
s:fate(boss, "find zzz")
assert(inbox.figures.count == 0 and #inbox.figures.rows == 0)

-- A figure that is away can be flagged as well and hears about it at the next visit.
s:fate(boss, "lift " .. q.number .. " Doch nicht")
assert(s:heard(q, "fate") == "flag 0")
s:leave(q)
s:fate(boss, flag .. "Wieder")
assert(register:flag("Emil:0").reason == "Wieder")
q = f:join(2, "Emil")
assert(f.inbox[2].permadeath)
s:fate(boss, "log 0")
local log = inbox.fates
assert(log.request == "0" and log.count == 0 and #log.rows == 3)
assert(log.rows[1].reason == "Wieder" and log.rows[2].deed == "lifted" and log.rows[3].author == "Ada West")
for _ = 1, 20 do register:note({figure = "X:0", person = "X", deed = "flagged", cause = "", reason = "r", author = "a", account = "b"}) end
s:fate(boss, "log 0")
assert(#inbox.fates.rows == 20 and inbox.fates.count == 1)
s:fate(boss, "log " .. inbox.fates.rows[20].id)
assert(#inbox.fates.rows == 3 and inbox.fates.count == 0)

-- The dead keep their state, and the files and the jobs know it.
s.patient = q
s:shoot(q)
s:consent(q)
for _, request in ipairs({flag .. "Grund", "lift " .. q.number .. " Grund"}) do
    s:fate(boss, request)
    assert(s:heard(boss, "fate") == "refused dead")
end
s:fate(boss, "find emil")
assert(inbox.figures.rows[1].state == 2)
local doctor, medical = p, s.sim.service.jobs
medical:assign("Nora:0", medical.jobs.ranks[10], "Nora", {name = "Test", account = "-"})
doctor.state.duty = doctor.rank:dress()
s.sim.service.records.units:update()
f:send(doctor, "file people emil")
assert(f.inbox[1].files.answers.people.rows[1].dead)
f:send(doctor, "file person " .. q.number)
assert(f.inbox[1].files.answers.person.died)
f:send(doctor, "file person " .. boss.number)
assert(not f.inbox[1].files.answers.person.died)
s.sim.open = true
f:send(doctor, "jobs find emil")
assert(not s:heard(doctor, "jobs"):find("Emil West", 1, true), "Nobody hires the dead")
s.sim.open = nil

-- Too many requests at once wait.
for _ = 1, 8 do s.sim.service:receive(boss, "fate find") end
assert(s:heard(boss, "fate") == "refused wait")
