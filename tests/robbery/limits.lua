-- The stop, newcomers, people on duty and everything that interrupts a robbery.
local Scene = require("tests.robbery.scene")
local Newcomers = require("games.linden.robbery.newcomers")
local s = Scene.new()
local ben, ida, doctor, officer = s.ben, s.ida, s.doctor, s.officer

-- Newcomers can neither be robbed nor rob. They may cut somebody loose.
local online = s.raids.newcomers.online
online[ida.number] = 0
s:surrender(ida)
for _, step in ipairs({"tie " .. ida.id .. " 1", "search " .. ida.id}) do assert(s:raid(ben, step) == "protected", step) end
online[ida.number], online[ben.number] = nil, Newcomers.seconds - 2
for _, step in ipairs({"tie " .. ida.id .. " 1", "search " .. ida.id}) do assert(s:raid(ben, step) == "green", step) end
s:run(2.2)
assert(online[ben.number] == Newcomers.seconds and not s:raid(ben, "search " .. ida.id))
s:run(1)
online[ida.number] = 0
s:run(0.2)
assert(s:heard(ben, "refused", "police") == "protected")
online[ida.number] = nil
assert(not s:step(ben, "tie " .. ida.id .. " 1", 4) and ida.state.tie == 1)
online[doctor.number] = 0
s:put(doctor, ida.x + 1, ida.z)
assert(not s:step(doctor, "cut " .. ida.id, 4) and not ida.state.tie)
online[doctor.number] = nil

-- The police has its own ways and does not rob anybody.
s:face(officer, ida)
s:surrender(ida)
assert(s:raid(officer, "search " .. ida.id) == "duty")
s:put(officer, Scene.field.x, Scene.field.z + 120)

-- "stop" ends everything at once: the work of others, the tie and every further attempt.
s:face(ben, ida)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:step(ben, "tie " .. ida.id .. " 1", 4))
assert(not s:raid(ben, "take " .. ida.id .. " cash"))
s:run(1)
local cents = ida.economy.cash
s:raid(ida, "stop")
assert(not ida.state.tie and not ida.state.cuffs and not s.police:working(ben) and ida.economy.cash == cents)
assert(s:heard(ben, "told") == "stopped" and s:heard(ida, "told") == "stop")
s:surrender(ida)
for _, step in ipairs({"tie " .. ida.id .. " 1", "search " .. ida.id}) do assert(s:raid(ben, step) == "calm", step) end

-- Between two steps the robber hears of it as well.
s.raids.ledger:purge(ida.number)
assert(not s:step(ben, "search " .. ida.id, 5))
s:raid(ida, "stop")
assert(s:heard(ben, "told") == "stopped")
s.raids.ledger:purge(ida.number)

-- Whoever says it while robbing nobody is left alone, but leaves others alone as well. Saying it again changes nothing.
s:surrender(ben)
s:raid(ben, "stop")
assert(s.raids.ledger:calms(ben.number))
s:raid(ben, "stop")
assert(#s.f.sent == 0)
ben.state.wave, ben.state.emote = 0, nil
s:surrender(ida)
assert(s:raid(ben, "search " .. ida.id) == "calm")
s.raids.ledger:purge(ben.number)

-- The limit counts from the last cash and not from a search long before it.
local unix, now = clock.unix, clock.unix()
clock.unix = function() return now end
s:change(ida, function(e) e.cash = 120000 end)
assert(not s:step(ben, "search " .. ida.id, 5))
now = now + 1790
assert(not s:step(ben, "take " .. ida.id .. " cash", 3) and ida.economy.cash == 70000)
now = now + 20
assert(s:step(ben, "take " .. ida.id .. " cash", 3) == "cap")
now = now + 1790
assert(not s:step(ben, "take " .. ida.id .. " cash", 3) and ida.economy.cash == 20000)
clock.unix = unix
s.raids.ledger:purge(ida.number)

-- Somebody unconscious may say it as well, and nobody outside of the scene gets anything out of it.
s:faint(ida)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:step(ben, "tie " .. ida.id .. " 1", 4))
s:raid(officer, "stop")
assert(ida.state.tie == 1 and #s.f.sent == 0 and not s.raids.ledger:calms(officer.number))
s:raid(ida, "stop")
assert(not ida.state.tie and ida.economy.rest > 0 and s.raids.ledger:calms(ida.number))
s.raids.ledger:purge(ida.number)
ida.economy.rest, ida.state.ragdoll = 0, nil

-- Hands that are busy, distance, a weapon and running.
s:put(ida, Scene.field.x, Scene.field.z + 32)
s:face(ben, ida)
s:surrender(ida)
for field, value in pairs({device = 1, carry = 3, sitting = true, cuffs = 1}) do
    ben.state[field] = value
    assert(s:raid(ben, "search " .. ida.id) == "busy", field)
    ben.state[field] = nil
end
ben.state.sitting = false
s:put(ben, ida.x, ida.z + 6)
assert(s:raid(ben, "search " .. ida.id) == "far" and s:raid(ben, "search 99") == "far" and s:raid(ben, "search " .. ben.id) == "far")
assert(s:raid(ben, "nonsense 4") == "invalid" and s:raid(ben, "") == "invalid")
s:face(ben, ida)
ida.state.weapon = 1
assert(s:raid(ben, "search " .. ida.id) == "armed")
ida.state.weapon = nil

-- A robbery lifts the hand off the table of a trade.
s:put(ben, Scene.field.x, Scene.field.z + 33.2)
s:stock(ida, {})
assert(not s:step(ben, "search " .. ida.id, 5) and s:heard(ben, "bags"))
s:close()
