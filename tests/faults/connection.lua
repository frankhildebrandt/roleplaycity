local Faults = require("engine.faults")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Host = require("tests.faults.host")
local Protocol = require("engine.protocol")
-- What a Lua error costs: one connection while handling a message, the process but no saved state in the simulation.
local now = 1000
local clockNow = clock.now
clock.now = function() return now end

-- Two players, and a message that always ends in an error after it has changed the figure.
local function scene()
    local f = Fixture.new()
    local server, host = Host.serve(f.sim)
    local anna, ben = f:join(1, "Anna"), f:join(2, "Ben")
    assert(f.sim.profiles:save(anna) and f.sim.profiles:save(ben))
    local receive = f.sim.service.receive
    f.sim.service.receive = function(self, player, data)
        if data ~= "boom" then return receive(self, player, data) end
        player.economy.cash = player.economy.cash + 5000
        error("secret " .. player.name)
    end
    return f, server, host
end

local function send(server, host, id, data)
    host:push("data", id, Protocol.events, data)
    return Host.logged(function() server:poll(0) end)
end

local function join(server, host, id, name)
    host:push("connect", id)
    return send(server, host, id, Protocol.join(Game, name))
end

-- Only the sender leaves. The last clean state stays, the log tells the place and nothing else, and the name is free.
local function single()
    local f, server, host = scene()
    local sim = f.sim
    local saved = f.store:read("Anna")
    host:push("data", 1, Protocol.events, "app boom")
    local log, err = send(server, host, 1, "app boom")
    assert(not err and not sim.players[1] and sim.players[2] and sim.count == 1 and host.closed[1] == 1, err)
    assert(f.store:read("Anna") == saved and not f.sim.profiles.saved.Anna)
    assert(log:find("^Lua error: %./tests[/\\]faults[/\\]connection%.lua:%d+: message withheld\nstack traceback:\n"), log)
    assert(not log:find("secret") and not log:find("Anna") and not log:find("boom") and select(2, log:gsub("Lua error", "")) == 1)
    sim:step()
    f.inbox[1], f.inbox[2] = Game.inbox.new(), Game.inbox.new()
    assert(join(server, host, 1, "Anna") == "" and sim.players[1] and sim.count == 2)
end

-- Whoever keeps causing errors waits longer every time, and the log stays short.
local function repeated()
    local f, server, host = scene()
    local waits, lines = {}, 0
    for _ = 1, 12 do
        local log = send(server, host, 1, "app boom")
        lines = lines + select(2, log:gsub("Lua error:", ""))
        local from = now
        repeat
            join(server, host, 1, "Anna")
            if not f.sim.players[1] then now = now + 5 end
        until f.sim.players[1]
        waits[#waits + 1] = now - from
    end
    assert(waits[1] == 0 and waits[2] == 30 and waits[3] == 60 and waits[7] == 600 and waits[12] == 600)
    assert(lines == 12, lines)
    now = now + Faults.memory + 1
    send(server, host, 1, "app boom")
    join(server, host, 1, "Anna")
    assert(f.sim.players[1], "An old fault still counts")
    local written = 0
    for i = 1, 200 do
        local log = Host.logged(function() server.faults:report("x", now + i / 10) end)
        written = written + select(2, log:gsub("Lua error:", ""))
    end
    assert(written <= Faults.burst)
    assert(Host.logged(function() server.faults:report("x", now + 90) end):find("^Left out %d+ more Lua errors\n"))
end

-- A join that fails halfway neither keeps the name nor touches somebody else who carries it.
local function joining()
    local f, server, host = scene()
    f.sim:leave(1)
    local arrive = Game.arrive
    Game.arrive = function() error("secret") end
    f.sim.game = Game
    local log = join(server, host, 1, "Anna")
    Game.arrive = arrive
    assert(log:find("^Lua error") and not f.sim.players[1] and not f.sim.profiles.saved.Anna and host.closed[1] == 1)
    join(server, host, 1, "Anna")
    assert(f.sim.players[1])
    join(server, host, 3, "Ben")
    assert(f.sim.players[2] and not f.sim.players[3] and f.sim.profiles.saved.Ben)
end

-- Even if leaving fails as well, the figure is gone and the others stay.
local function stuck()
    local f, server, host = scene()
    local depart = Game.depart
    Game.depart = function() error("secret") end
    send(server, host, 1, "app boom")
    Game.depart = depart
    assert(not f.sim.players[1] and f.sim.count == 1 and not f.sim.profiles.saved.Anna and host.closed[1] == 1)
    f.sim:step()
end

-- The simulation has no culprit. Everybody else is saved even if one record cannot be written, and the process ends.
local function simulation()
    local f, server = scene()
    local sim, flushed = f.sim, 0
    server.database = {update = function() end, flush = function() flushed = flushed + 1 return true end}
    sim.service.flush = function() flushed = flushed + 1 error("secret") end
    sim.players[2].economy.cash = 4321
    sim.players[1].state = nil
    local steps = 0
    sim.step = function()
        steps = steps + 1
        error("secret")
    end
    now = now + 1
    local log, err = Host.logged(function() server:serve() end)
    assert(steps == 1 and err and err:find("The server ended after a Lua error"), err)
    assert(flushed == 2 and not log:find("secret") and f.store:read("Ben"):find(":4321:", 1, true))
    assert(log:find("Could not save character profile: error", 1, true))
end

-- Messages of LuaJIT are useful and harmless, all others may quote something.
local function wording()
    local function trace(action) return select(2, xpcall(action, Faults.trace)):match("^[^\n]*") end
    assert(trace(function() return nil + 1 end):find("attempt to perform arithmetic on a nil value", 1, true))
    assert(trace(function() return ("x"):rep({}) end):find("(number expected, got table)", 1, true))
    for _, bad in ipairs({"Nora West", "a/b.lua:1: Nora", {}, 7, "bad argument #1 to 'x' (Nora)"}) do
        assert(trace(function() error(bad, 0) end):find("message withheld$"))
    end
    for _, source in ipairs({"@./tests/faults/x.lua", "@./tests\\faults\\x.lua"}) do
        assert(trace(assert(loadstring("error('x')", source))):find(source:sub(2) .. ":1: message withheld", 1, true))
    end
    local chunk = assert(loadstring("error('x')", "private text\nmore"))
    assert(not select(2, xpcall(chunk, Faults.trace)):find("private"))
end

single()
repeated()
joining()
stuck()
simulation()
wording()
clock.now = clockNow
