local Holdings = require("tests.holdings")
local Scene = require("tests.cast.scene")
-- The main figure is the one of the login. Another one can take its place, and no figure needs another to live on.
local s = Scene.new()
s:create("Mila Sand", 41)
s:create("Ove Brandt", 63)
assert(s:figures() == "Test West* Mila Sand [Ove Brandt]")
assert(s:figure("main 2") == "main" and s:figures() == "Test West Mila Sand* [Ove Brandt]")
s:rejoin(1)
assert(s:player(1).characterName == "Mila Sand" and s:player(1).account == "Test")
assert(s:figures() == "Test West [Mila Sand*] Ove Brandt")

-- Somebody else with the name of the account cannot slip in meanwhile.
assert(not s.sim:join(6, "Test"))

-- The main figure starts over, for example after its death. Everybody else lives on, and the account may go on with them.
local look = Holdings.basic(s:player(2).state.look)
local me = s:player(1)
me.resetGranted = true
s.server.admissions.records[1].roles = {team = true}
local name = s.server.admissions.name
function s.server.admissions:name(host, id)
    local account, _, roles = name(self, host, id)
    return account, true, roles
end
s.sim.tick = s.sim.tick + 10
s.server:receive(1, 0, "reset 22 " .. look .. " Lotte Kruse")
assert(s:player(1).characterName == "Lotte Kruse", s:player(1).characterName)
s:rejoin(1)
assert(s:figures() == "Test West [Lotte Kruse*] Ove Brandt")
assert(s:figure("play 3") == nil and s:player(1).characterName == "Ove Brandt")
assert(s:figure("play 1") == nil and s:player(1).characterName == "Test West")
