local Clock = require("games.linden.devices.clock")
local Memory = require("games.linden.devices.memory")
-- The alarm of the phone while a game master moves the island clock.
local memory, state, rings = Memory.new(), {}, 0
memory:set("alarm", 420)
memory:set("armed", 1)
local hud = {memory = memory, sheet = function() return state end, chime = function() rings = rings + 1 end}
local inbox = {notify = function() end}
local function run(from, to, step)
    for minute = from, to, step do Clock.tick(hud, {inbox = inbox, stamp = minute * 60}) end
end

run(415, 425, 1)
assert(rings == 1, "The alarm rings on its minute")
run(424, 400, -1)
assert(rings == 1, "It does not ring backwards")
run(401, 430, 1)
assert(rings == 1, "It does not ring twice for the same minute")
run(431, 1440 + 425, 1)
assert(rings == 2, "It rings again the next day")
