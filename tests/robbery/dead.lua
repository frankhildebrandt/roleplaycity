-- The dead keep what they had, and the time on the ground stands still for somebody who has lost the connection.
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local sim, ben, ida = s.sim, s.ben, s.ida

-- Somebody unconscious who leaves in the middle of a robbery does not come closer to waking up or to dying.
s:faint(ida)
assert(not s:step(ben, "search " .. ida.id, 5))
ida.faint = {cause = "wound", served = true, lying = 0, doomed = 1}
ida.economy.rest = 2
sim:part(ida.id)
assert(sim.players[ida.id] == ida and ida.absent)
s:run(10)
assert(ida.economy.rest == 2 and not ida.dead)
assert(not s:step(ben, "take " .. ida.id .. " pocket spark", 3) and Scene.total("spark", ben) == 3)
ida = s.f:join(ida.id, ida.name)
assert(ida.economy.rest == 2 and Scene.total("spark", ida) == 0 and not ida.dead)

-- The figure dies while somebody takes something. Nothing has moved, and nobody takes or adds anything after that.
ida.economy.rest = 60
assert(not s:step(ben, "search " .. ida.id, 5))
assert(not s:raid(ben, "take " .. ida.id .. " pocket haze"))
assert(sim.service.fates:die(ida, "consent"))
local content = Scene.content(ida)
s:run(4)
assert(s:heard(ben, "refused", "police") == "dead" and not s.police:working(ben))
assert(Scene.total("haze", ida) == 5 and Scene.total("haze", ben) == 0)
for _, step in ipairs({"search %d", "tie %d 1", "take %d pocket haze"}) do
    assert(s:raid(ben, step:format(ida.id)) == "dead", step)
end
s.f.sent = {}
sim.service:receive(ben, ("slip %d pocket 1 1 ziptie"):format(ida.id))
assert(s:heard(ben, "refused", "slip") == "offline")
assert(Scene.content(ida) == content)
