-- A server run with its clients and a database that the next run opens again.
local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local address = "127.0.0.1"

return function(connect)
    local database, clients = connect(), {}
    local server = Server.new(Game, {host = address, port = 0, database = database})
    local s = {server = server, database = database}

    function s.await(condition, label)
        local deadline = clock.now() + 5
        repeat
            server:poll(1)
            server:update()
            for _, client in pairs(clients) do client:poll() end
            if condition() then return end
        until clock.now() >= deadline
        error("Timeout: " .. label)
    end

    function s.join(name)
        local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
        clients[name] = client
        s.await(function() return client.inbox.number end, name)
        return client
    end

    -- The connection of a client ends without a word.
    function s.cut(name)
        local id = clients[name].id
        clients[name] = nil
        server.host:disconnect(id)
        server:handle("disconnect", id)
    end

    function s.stop()
        for name in pairs(clients) do s.cut(name) end
        assert(database:flush(5) and database:waiting() == 0)
        database.link:reset()
    end
    return s
end
