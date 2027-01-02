local Business = require("tests.fuzz.business")
local Collector = require("tests.fuzz.collector")
local Crowd = require("tests.fuzz.crowd")
local Hand = require("tests.fuzz.hand")
local Requests = require("tests.fuzz.requests")
local Screen = require("tests.fuzz.screen")
local Spots = require("tests.fuzz.spots")
-- One of ten players presses keys, clicks and types at random while the others call, write and pay. Every screen can be
-- opened, drawn and left again.
-- Usage for a longer search: roleplaycity test fuzz_client SEED INPUTS
local collector = Collector.new(tonumber(arg[3]) or 2)
local crowd, random = Crowd.new(collector), math.random
local sim, screen, seen = crowd.sim, Screen.new(crowd), {}
Business(sim)
local hand = Hand.new(screen)

for _ = 1, tonumber(arg[4]) or 6000 do
    local id = random(2, Crowd.size)
    if random(3) == 1 then crowd:ask(id, Requests.service({crowd.players[1]}, crowd.players[id])) end
    if random(5) == 1 and not screen:open() then
        local fitting = Spots.visit(sim, crowd.players[1])
        if fitting then crowd:ask(1, fitting) end
    end
    local describe, event = hand:move()
    collector:try(describe, screen.step, screen, event)
    crowd:step()
    seen[screen:open() or "street"] = true
end
collector:finish()
for _, name in ipairs({"street", "home", "contacts", "thread", "call", "map", "pockets", "sheet", "settings", "gestures", "menu"}) do
    assert(seen[name], "Nobody ever opened " .. name)
end
