-- A real server draws other numbers after every start. Everything else keeps its fixed sequence, so the tests can rely on it.
local Server = require("engine.server")
local launch = require("engine.launch")
local create, start, watch, write = Server.new, process.start, clock.watchShutdown, print
local drawn = {}
Server.new = function()
    drawn[#drawn + 1] = math.random(100000, 999999)
    return {host = {port = function() return 0 end}, serve = function() end}
end
process.start, clock.watchShutdown, print = function() end, function() end, function() end
for _, mode in ipairs({"server", "server", "play", "check", "check"}) do
    math.randomseed(1)
    launch({title = "Test"}, {host = "127.0.0.1", port = 0}, mode)
end
Server.new, process.start, clock.watchShutdown, print = create, start, watch, write
math.randomseed(1)
local fixed = math.random(100000, 999999)
assert(drawn[1] ~= fixed and drawn[2] ~= fixed and drawn[3] ~= fixed and drawn[1] ~= drawn[2], "Every start repeated the same numbers")
assert(drawn[4] == fixed and drawn[5] == fixed, "The check has to stay the same")
