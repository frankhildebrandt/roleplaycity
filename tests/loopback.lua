local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local address = "127.0.0.1"

-- Open a server on a free port of this machine. Returns it, a function that lets somebody join over a real connection,
-- and one that runs both ends until a condition holds.
return function()
    local server, clients = Server.new(Game, {host = address, port = 0}), {}
    local function connect(name)
        local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
        clients[#clients + 1] = client
        return client
    end
    local function await(condition, label, seconds)
        local deadline = clock.now() + (seconds or 4)
        repeat
            server:poll(1)
            server:update()
            for _, client in ipairs(clients) do
                client:poll()
                assert(not client.closed, client.status)
            end
            if condition() then return end
        until clock.now() >= deadline
        error("Timeout: " .. tostring(label))
    end
    return server, connect, await
end
