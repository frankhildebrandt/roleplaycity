local Board = require("games.linden.errands.board")
local Game = require("games.linden")
local Scene = require("tests.cast.scene")
local Terms = require("games.linden.errands.terms")
-- What counts for the account as a whole, and what happens if the change to another figure breaks off.
local s = Scene.new()
local sim = s.sim
local second = s:create("Mila Sand", 41)

-- The parcels of one figure count for the other one as well.
local taken = sim.service.errands.taken
taken.Test = {}
for i = 1, Terms.most do taken.Test[i] = {ends = sim.tick + 1e6} end
s:put(1, Board.x, Board.z + 1.2)
s:ask(1, "errand look")
assert(#s:heard(1, "^errand offers 0") == 1)
taken.Test = nil

-- The team finds every figure of an account by its pseudonym.
s:grant(1, {team = true, leadership = true})
Game.admin.sync(s.server, s:player(1))
s:ask(1, "jobs find 0 test")
local answer = table.concat(s:heard(1, "Mila Sand"))
assert(answer:find("Mila Sand", 1, true) and answer:find("Test West", 1, true), answer)
s:grant(1, {team = true})
Game.admin.sync(s.server, s:player(1))

-- An operator may have deleted a figure. The next one gets a number nobody had.
local list = sim.service.cast.accounts.Test
list[2].number = 5
assert(s:figure("new") == nil)
s:register("Ove Brandt", 63)
assert(list[3].number == 6 and s:figure("play 5") == nil and s:player(1).name == second.name)

-- An error in the middle of the change costs the connection, but neither of the figures.
local introduce = sim.introduce
sim.introduce = function() error("broken") end
local done, reason = pcall(s.figure, s, "play 1")
sim.introduce = introduce
assert(done or tostring(reason):find("broken", 1, true))
if s:player(1) then sim:expel(1, s:player(1).name) end
s:rejoin(1)
assert(s:player(1).characterName == "Test West")
assert(s:figure("play 5") == nil and s:figure("play 1") == nil and s:player(1).characterName == "Test West")
