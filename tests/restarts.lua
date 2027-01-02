-- The notice of a planned restart on its way from the publisher's file over a real connection to the players.
local Restarts = require("engine.restarts")
local Server = require("engine.server")
assert(not Restarts.configured(), "Without a publisher there is nothing to announce")

local players, plan = os.tmpname(), os.tmpname()
local time, now = os.time, 1800000000
os.time = function() return now end

local function write(path, text)
    local file = assert(io.open(path, "wb"))
    assert(file:write(text) and file:close())
end

local function counted()
    local file = assert(io.open(players, "rb"))
    local text = file:read("*a")
    file:close()
    return text
end

-- What the players hear about this content of the file, by a server that has been running since before.
local function heard(text, earlier)
    write(plan, earlier or "")
    local restarts, news = Restarts.new(players, plan), nil
    write(plan, text)
    restarts:update(3, 1, function(packet) news = packet end)
    assert(counted() == "3 1800000000\n")
    return news
end
assert(heard("1800000300\n") == "restart 300")
assert(heard("1800000000\n") == "restart 0" and heard("1799999990\n") == "restart 0")
for _, text in ipairs({"", "\n", "soon\n", "-5\n", "18000003001800000300\n", "1800003600\n", "1799999900\n", "1800000300 now\n"}) do
    assert(not heard(text), text)
end
assert(not heard("1800000300\n", "1800000300\n"), "A time left behind by an earlier restart must not appear")
assert(heard("1800000300\n", "1799999000\n") == "restart 300")
os.remove(plan)
assert(not Restarts.new("/nowhere/players", plan):update(1, 1, error), "An unwritable count must not disturb the game")

-- The publisher must not take a game for empty that somebody has just joined. Everything else waits for its second.
local crowd = Restarts.new(players, plan)
for _, step in ipairs({{0, 1, 0}, {1, 1.1, 1}, {2, 1.2, 1}, {2, 2.1, 2}, {0, 2.2, 0}, {0, 3.2, 0}}) do
    crowd:update(step[1], step[2], error)
    assert(counted() == step[3] .. " 1800000000\n", "count at " .. step[2])
end

local server, connect, await = require("tests.loopback")()
server.restarts = Restarts.new(players, plan)
-- Without the wait between two looks at the files.
local function look() server.restarts.nextCheck = 0 end
local anna = connect("Anna")
await(function() return anna.id and server.sim.count == 1 end, "join")
look()
await(function() return counted() == "1 1800000000\n" end, "count")
assert(not anna.restartAt)

-- Nobody in the game can start, change or end an announcement.
for _, forged in ipairs({"restart 5", "restart", "app restart 5", "app admin restart 5"}) do anna:action(forged) end
write(plan, "1800000300\n")
look()
await(function() return anna.restartAt end, "announcement")
assert(math.abs(anna.restartAt - clock.now() - 300) < 2)
anna:action("restart 5")
now = now + 240
local ben = connect("Ben")
await(function() return ben.restartAt end, "late join")
assert(math.abs(ben.restartAt - clock.now() - 60) < 2 and anna.restartAt - clock.now() > 200)
look()
await(function() return counted() == "2 1800000240\n" end, "second count")

os.remove(plan)
look()
await(function() return not anna.restartAt and not ben.restartAt end, "withdrawal")
local cleo = connect("Cleo")
await(function() return cleo.id and cleo.tick >= 0 end, "join after the withdrawal")
assert(not cleo.restartAt)
os.time = time
os.remove(players)
