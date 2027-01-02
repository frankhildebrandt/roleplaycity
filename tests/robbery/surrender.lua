-- Raised hands stay up until their owner decides otherwise, and only they open the way to anything else.
local Kit = require("tests.luggage")
local Scene = require("tests.robbery.scene")
local Surrender = require("games.linden.robbery.surrender")
local s = Scene.new()
local ben, ida = s.ben, s.ida

-- Nobody can be tied or searched who does neither surrender nor lie there unconscious.
for _, step in ipairs({"tie " .. ida.id .. " 1", "search " .. ida.id}) do
    assert(s:raid(ben, step) == "yield", step)
end
assert(s:raid(ben, "take " .. ida.id .. " cash") == "search" and not s.police:working(ben))
ida.state.cuffs = 1
assert(s:raid(ben, "search " .. ida.id) == "yield")
ida.state.cuffs = nil

-- The gesture holds, and the weapon goes away with it.
ida.state.weapon = 1
s:surrender(ida)
assert(Surrender.is(ida.state) and not ida.state.weapon)
s:run(8)
assert(ida.state.wave == Surrender.held and Surrender.is(ida.state))
ida.move = {x = 0, z = 1, run = false}
s:run(0.1)
assert(Surrender.is(ida.state))
ida.move = nil
s:face(ben, ida)

-- Lowering the hands ends the work that has begun.
assert(not s:raid(ben, "search " .. ida.id) and s:heard(ida, "told") == "search")
s:run(1)
ida.nextAction = nil
assert(s.sim:action(ida, "cancel") and not Surrender.is(ida.state))
s:run(0.3)
assert(s:heard(ben, "refused", "police") == "yield" and not s.police:working(ben))

-- So do running and another gesture. Every other gesture keeps its two seconds.
s:surrender(ida)
ida.speed = 6
require("games.linden.activities").tick(ida, 0.5, nil, 0, s.sim.players)
require("games.linden.activities").tick(ida, 1, nil, 0, s.sim.players)
assert(not Surrender.is(ida.state))
ida.speed = 0
s:surrender(ida)
ida.nextAction = nil
assert(s.sim:action(ida, "emote:9") and not Surrender.is(ida.state))
s:run(2.2)
assert(ida.state.wave == 0 and not ida.state.emote)

-- A weapon in the hand lowers the arms, and putting it away does not raise them again.
s:stock(ida, {knife = 1})
s:surrender(ida)
s:run(0.5)
s.f:send(ida, ("econ %d use %s"):format(ida.economy.revision, Kit.at(ida.economy.pocket, "knife")))
assert(ida.state.weapon)
s:run(1.6)
assert(not ida.state.emote and ida.state.wave == 0)
require("games.linden.combat").holster(ida)
assert(not Surrender.is(ida.state))

-- On a chair X takes the hands down first, and only then stands up. Getting into a car takes them down as well.
ida.state.sitting = true
s:surrender(ida)
s:run(0.5)
ida.nextAction = nil
assert(Surrender.is(ida.state) and s.sim:action(ida, "cancel") and not Surrender.is(ida.state) and ida.state.sitting)
ida.state.sitting = false
local car = s.sim.world.vehicles.list[3]
s:put(ida, car.x + 1.6 * math.cos(car.yaw), car.z - 1.6 * math.sin(car.yaw))
s:surrender(ida)
assert(s.sim.world.vehicles:use(ida, s.sim.players) and ida.state.car and not ida.state.emote)
s:close()
