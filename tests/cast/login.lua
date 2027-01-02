local Game = require("games.linden")
local Scene = require("tests.cast.scene")
-- The state of every figure outlasts a lost connection, a stopped server and a crash, and a half-finished one is no trap.
local s = Scene.new()
local sim, store = s.sim, s.f.store
local second = s:create("Mila Sand", 41)
second.economy.cash = 55
s:put(1, -108, 130)
local saved = assert(Game.profile.encode(second))
s:rejoin(1)
assert(s:player(1).name == "Test" and store:read(second.name) == saved)
assert(s:figure("play 2") == nil and Game.profile.encode(s:player(1)) == saved)

-- A Lua error keeps the last saved state and frees the account.
s:player(1).economy.cash = 999999
sim:expel(1, "Test")
assert(not s:player(1) and store:read(second.name) == saved)
s:rejoin(1)
assert(s:player(1).name == "Test" and sim.count == 4)
assert(s:figure("play 2") == nil and sim:flush() and s:player(1).economy.cash == 55)

-- Half a registration is forgotten, and the next one takes its place.
assert(s:figure("new") == nil)
local draft = s:player(1).name
s:rejoin(1)
assert(s:player(1).name == "Test" and s:figures() == "[Test West*] Mila Sand")
assert(s:figure("new") == nil and s:player(1).name == draft)
assert(s:figure("back") == nil and s:player(1).name == "Test")
assert(s:figure("back") == "gone")

-- An account whose main figure is gone registers it anew or goes on with another one.
local list = sim.service.cast.accounts.Test
list[3] = {number = 3, key = "neben-0000000000", name = "Ove Brandt"}
list.main = list[3]
sim:leave(1)
s.f:join(1, "Test", true)
s:grant(1, {team = true})
assert(not s:player(1).created and s:figures() == "Test West Mila Sand [Ove Brandt*]")
assert(s:figure("play 2") == nil and s:player(1).name == second.name)
assert(s:figure("play 3") == nil and not s:player(1).created)
assert(s:figure("back") == nil and s:player(1).name == "Test")
