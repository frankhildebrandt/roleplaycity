local Collector = require("tests.fuzz.collector")
local Crowd = require("tests.fuzz.crowd")
local Requests = require("tests.fuzz.requests")
local Spots = require("tests.fuzz.spots")
-- Ten players walk, drive, sit, lie, climb and carry all over the world, leave in the middle of it and come back. Whatever
-- they do, the server goes on, others can see them and they can be saved.
-- Usage for a longer search: roleplaycity-server test fuzz_spots SEED STEPS
local collector = Collector.new(tonumber(arg[3]) or 1)
local crowd, random = Crowd.new(collector), math.random
local sim, moves, seen = crowd.sim, {}, {}
local states = {"sitting", "car", "bed", "climb", "carry", "ragdoll"}

local function stroll()
    if random(3) == 1 then return {x = 0, z = 0} end
    return {x = random() * 2 - 1, z = random() * 2 - 1, run = random(2) == 1, control = random(8) == 1}
end

for _ = 1, tonumber(arg[4]) or 2400 do
    for id, player in ipairs(crowd.players) do
        if random(1500) == 1 then
            collector:try("leave", sim.leave, sim, id)
            crowd:admit(id)
            player = crowd.players[id]
        end
        local fitting = random(12) == 1 and Spots.visit(sim, player)
        if fitting then
            player.nextAction = 0
            crowd:ask(id, fitting)
        elseif random(4) == 1 then
            crowd:ask(id, random(8) > 1 and Requests.action(crowd.players, player) or Requests.service(crowd.players, player))
        end
        if random(25) == 1 then moves[id] = stroll() end
        if moves[id] then sim:input(player, moves[id]) end
        for _, state in ipairs(states) do seen[state] = (seen[state] or 0) + (player.state[state] and 1 or 0) end
    end
    crowd:step()
end
collector:finish()
for _, state in ipairs(states) do assert(seen[state] > 0, "Nobody was ever in the state " .. state) end
