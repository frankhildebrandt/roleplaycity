-- Whoever loses the connection in a robbery and comes back goes on where it broke. The scene only ends with the word, by
-- going away or after two minutes.
local Hotline = require("games.linden.social.hotline")
local Medics = require("games.linden.aid.medics")
local Scene = require("tests.robbery.scene")
local Shift = require("games.linden.jobs.shift")
local Surrender = require("games.linden.robbery.surrender")
local s = Scene.new()
local sim, ben, ida, doctor, officer = s.sim, s.ben, s.ida, s.doctor, s.officer
for i, player in ipairs({s.chief, officer, doctor}) do s:put(player, Scene.field.x, Scene.field.z + 200 + 8 * i) end
local function content() return Scene.total("haze", ben, ida), Scene.total("spark", ben, ida) end
local haze, spark = content()

-- The victim comes back with another number while somebody takes something: same place, hands up, and still searched.
s:surrender(ida)
s:run(1)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:raid(ben, "take " .. ida.id .. " pocket haze"))
s:run(1)
local x, z = ida.x, ida.z
sim:part(ida.id)
s:run(1)
assert(s.police:working(ben))
s.f.sent = {}
ida = s.f:join(9, ida.name)
assert(Surrender.is(ida.state) and math.abs(ida.x - x) < 0.01 and math.abs(ida.z - z) < 0.01)
local left = tonumber(s:heard(ida, "scene"))
assert(left > 115 and left < 120 and s.f.inbox[ida.id].raided)

assert(s:heard(ben, "bags"):match("^(%d+)\t") == "9")
s:run(1)
assert(not s.police:working(ben) and Surrender.is(ida.state))
local now, later = content()
assert(now == haze and later == spark)
assert(not s:step(ben, "take 9 pocket haze", 3))
assert(Scene.total("haze", ben) == haze and Scene.total("haze", ida) == 0 and Surrender.is(ida.state))

-- So does the robber, and what they have found still counts.
sim:part(ben.id)
s.f.sent = {}
ben = s.f:join(8, ben.name)
assert(s:heard(ben, "bags"):match("^(%d+)\t") == "9" and not s:heard(ben, "scene"))
assert(not s:step(ben, "take 9 pocket spark", 3) and Scene.total("spark", ben) == spark)

-- Somebody unconscious reads at once that the scene goes on and can end it.
s:stock(ida, {haze = 2})
s:faint(ida)
sim:part(ida.id)
ida = s.f:join(7, ida.name)
assert(require("games.linden.robbery.inbox").concerns(s.f.inbox[7], ida.state) and not ida.state.emote)
s.raids:receive(ida, "stop")
assert(s:raid(ben, "search 7") == "calm")
sim:part(ida.id)
s.f.sent = {}
ida = s.f:join(7, ida.name)
assert(not s:heard(ida, "scene") and not s.f.inbox[7].raided)

-- Going away forgets what was found, and so does the end of the scene. Nothing of it stays behind.
s.raids.ledger.list = {}
ida.economy.rest = 600
assert(not s:step(ben, "search 7", 5))
local there = ben.z
s:put(ben, ben.x, there + 30)
s:run(0.6)
s:put(ben, ben.x, there)
assert(s:raid(ben, "take 7 pocket haze") == "search")
assert(not s:step(ben, "search 7", 5))
s:run(121)
assert(s:raid(ben, "take 7 pocket haze") == "search" and not next(s.raids.victims) and not next(s.raids.robbers))

-- Nobody counts on people on duty whose connection is gone.
Scene.shift(doctor, 8)
assert(Medics.ready(sim, ida) and Shift.base(officer) == 1 and Shift.may(officer, "arrest"))
officer.hotline = Shift.desk(officer)
assert(Hotline.desk(officer) and Shift.works(officer, officer.rank.job))
for _, player in pairs(sim.players) do if Medics.is(player) or Shift.base(player) == 1 then player.absent = sim.tick end end
assert(not Medics.ready(sim, ida) and not Shift.base(officer) and not Shift.may(officer, "arrest") and not Hotline.desk(officer))
assert(not Shift.works(officer, officer.rank.job))
