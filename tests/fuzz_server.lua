local Business = require("tests.fuzz.business")
local Collector = require("tests.fuzz.collector")
local Crowd = require("tests.fuzz.crowd")
local Requests = require("tests.fuzz.requests")
local shift = require("tests.shift")
-- Ten players send whole and broken requests in any order. None of them may end in a Lua error, neither on the server nor
-- on the phone that reads the answer. Usage for a longer search: roleplaycity-server test fuzz_server SEED ROUNDS
local collector = Collector.new(tonumber(arg[3]) or 31)
local crowd, random = Crowd.new(collector), math.random
Business(crowd.sim)

local changes = {
    function(player) shift(player, random(15)) end,
    function(player) shift(player) end,
    function(player) player.state.cuffs = not player.state.cuffs and 1 or nil end,
    function(player) player.teamRoles = {gamemaster = true, team = random(2) == 1} end,
    function(player) player.economy.bank, player.economy.cash = 90000000, 9000000 end,
}

for _ = 1, tonumber(arg[4]) or 1200 do
    for id, player in ipairs(crowd.players) do
        if random(30) == 1 then Requests.pick(changes)(player) end
        player.nextAction = 0
        local kind = random(5) == 1 and "action" or "service"
        crowd:ask(id, Requests[kind](crowd.players, player))
    end
    crowd:step()
end
assert(crowd.answers > 1000, "The requests hardly reach the game")
collector:finish()
