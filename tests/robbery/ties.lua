-- Ties need an article and a helpless person, hold the hands like cuffs and never for good.
local Scene = require("tests.robbery.scene")
local Ties = require("games.linden.robbery.ties")
local s = Scene.new()
local ben, ida, doctor, officer = s.ben, s.ida, s.doctor, s.officer

local function tied(kind) return ida.state.cuffs == (kind and 2 or nil) and ida.state.tie == kind end

-- The article is used up at the moment the tie closes.
s:surrender(ida)
assert(not s:raid(ben, "tie " .. ida.id .. " 1") and s:heard(ida, "told") == "tie")
s:run(2)
assert(tied(nil) and Scene.total("ziptie", ben) == 3)
s:run(2.3)
assert(tied(1) and Scene.total("ziptie", ben) == 2 and ida.state.wave == 0)
assert(s:raid(ben, "tie " .. ida.id .. " 1") == "bound")

-- Tied hands neither call nor trade nor use anything, but somebody else can report it.
s:run(0.5)
s.f.sent = {}
s.f:send(ida, "alarm 110 Hilfe")
assert(s.f.sent[#s.f.sent][2] == "error cuffed")
assert(not s.sim.service.hotline.cases[1])
s.f:send(doctor, "alarm 110 Überfall in der Gasse")
assert(s.f.sent[#s.f.sent][2] ~= "error cuffed")
assert(s:raid(ida, "cut " .. ben.id) == "free" and s:raid(ida, "search " .. ben.id) == "busy")

-- A tie gives the police no rights over the victim, and no locksmith is needed.
s:face(officer, ida)
s:refused(officer, "search " .. ida.id, "cuffs")
s:put(officer, Scene.field.x, Scene.field.z + 120)
assert(not s.police.bonds:guarded(ida))

-- Somebody else needs seconds, alone it takes much longer. The rest stays for the police.
assert(not s:step(doctor, "stop", 0))
s:face(doctor, ida)
local refusal = s:step(doctor, "cut " .. ida.id, 4)
assert(not refusal and tied(nil) and s:heard(ida, "told") == "free")
local trace = s.police.traces.list[#s.police.traces.list]
assert(trace.kind == "tie" and trace.mark == "ziptie")
s:put(doctor, Scene.field.x, Scene.field.z + 140)
s:face(ben, ida)
s:surrender(ida)
assert(not s:step(ben, "tie " .. ida.id .. " 2", 4) and tied(2) and Scene.total("rope", ben) == 0)
assert(not s:raid(ida, "loose"))
s:run(10)
assert(tied(2))
s:run(20.3)
assert(tied(nil) and s:heard(ida, "told") == "free")
assert(s:raid(ida, "loose") == "free")

-- The officer packs it with a name.
s:face(officer, ida)
s.f.sent = {}
s.f:send(officer, "police collect")
assert(s:answer(officer, "packed")[1]:find("Durchtrennte", 1, true), s:answer(officer, "packed")[1])

-- Real cuffs replace a tie and do not come off with it.
s:face(ben, ida)
s:surrender(ida)
assert(not s:step(ben, "tie " .. ida.id .. " 1", 4) and tied(1))
s:face(officer, ida)
s:accepted(officer, "cuff " .. ida.id .. " 2")
assert(ida.state.cuffs == 2 and not ida.state.tie and not s.raids.ties.kept[ida.number])
assert(s:raid(ida, "loose") == "free")
s:accepted(officer, "cuff " .. ida.id .. " 0")
assert(not ida.state.cuffs)
s:put(officer, Scene.field.x, Scene.field.z + 120)

-- No tie outlasts its time, also while nobody is around to help.
s:face(ben, ida)
s:surrender(ida)
assert(not s:step(ben, "tie " .. ida.id .. " 1", 4) and tied(1))
local now = clock.unix
clock.unix = function() return now() + Ties.last + 1 end
s:run(0.6)
clock.unix = now
assert(tied(nil) and s:heard(ida, "told") == "slipped")

-- Without the article nothing begins, and nothing is used up when the person gets away.
s:stock(ben, {})
s:surrender(ida)
assert(s:raid(ben, "tie " .. ida.id .. " 1") == "goods" and s:raid(ben, "tie " .. ida.id .. " 3") == "invalid")
s:stock(ben, {ziptie = 1})
assert(not s:raid(ben, "tie " .. ida.id .. " 1"))
s:run(1)
s:put(ida, Scene.field.x, Scene.field.z + 60)
s:run(0.2)
assert(s:heard(ben, "refused", "police") == "far" and Scene.total("ziptie", ben) == 1 and tied(nil))
s:close()
