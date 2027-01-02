local Scene = require("tests.gamemaster.scene")
-- Whatever a game master has started can be ended, also among many others, and it ends with the server.
local s = Scene.new()
local sim, look = s.sim, s:player(2).state.look
s.f:join(125, "Zoe")
s:grant(125, {gamemaster = true})

-- More guests than fit into one message. The own one still has its button.
for id = 5, 124 do
    sim.players[id] = {id = id, guest = {name = "Peer" .. id, characterName = ("Ü"):rep(32)}, characterAge = 30,
                       characterName = ("Ü"):rep(32), state = {look = look}}
end
assert(s:ask(125, "direct run role 52 " .. look .. " Jonte Ahlers") == "started")
assert(s:ask(125, "direct run hide") == "started")
local running = s:inbox(125).direction.running
assert(#running < 120 and running[1].key == "role" and running[2].key == "hide" and not running[3].key)
for id = 5, 124 do sim.players[id] = nil end

-- The server ends like every evening.
s:direct("run hide", "started")
sim:flush()
sim.service:flush()
local ends = {}
for _, entry in ipairs(s.tools.journal.list) do ends[entry.deed .. " " .. entry.name] = true end
assert(ends["Gastrolle beendet: Jonte Ahlers Zoe West"] and ends["Beendet: Unsichtbar Zoe West"]
    and ends["Beendet: Unsichtbar Test West"])
