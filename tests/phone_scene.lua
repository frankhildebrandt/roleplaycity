-- A server with phones that receive what the server sends, and a database that answers from a script.
local Database = require("engine.database")
local Game = require("games.linden")
local Schema = require("games.linden.social.schema")
local Simulation = require("engine.simulation")
local Scene = {}

-- Every request takes two seconds here, since both ends count the age of a message in whole seconds.
local real = {now = clock.now, unix = clock.unix}
function Scene.open()
    Scene.passed = 0
    clock.now = function() return real.now() + Scene.passed end
    clock.unix = function() return real.unix() + Scene.passed end
end

function Scene.close()
    clock.now, clock.unix = real.now, real.unix
end

-- A server with its phones. What each client receives stays in `wire`.
function Scene.new(database)
    local s = {inbox = {}, wire = {}, sim = Simulation.new(Game)}
    s.service = Game.service.new(s.sim, function(id, data)
        table.insert(s.wire[id], data)
        s.inbox[id]:receive(data)
    end, database)
    s.sim.service = s.service

    function s:join(id, name, reset)
        local player = self.sim:join(id, name)
        player.resetUsed = reset
        self.inbox[id], self.wire[id] = Game.inbox.new(), {}
        self.service:join(player)
        return player, self.inbox[id]
    end

    function s:send(player, data)
        self.sim.tick, Scene.passed = self.sim.tick + 30, Scene.passed + 2
        self.service:receive(player, data)
    end

    function s:heard(id, text)
        return table.concat(self.wire[id], "\n"):find(text, 1, true) ~= nil
    end
    return s
end

-- A database that answers from a script. Every statement is kept, so the test sees what would be stored.
function Scene.scripted()
    local link = {sent = {}, status = "done"}
    function link:open() return self.down and "offline" or "ready" end
    function link:send(sql, values)
        if not sql:match("^SELECT") then table.insert(self.sent, {sql = sql, values = values}) end
        self.select = sql:match("^SELECT coalesce")
        return true
    end
    function link:poll() return self.status end
    function link:rows() return self.select and {{tostring(#Schema)}} or {} end
    function link:error() return "scripted" end
    return link, Database.new(link)
end

return Scene
