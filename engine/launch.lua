local Server = require("engine.server")

-- Only a supervised game server publishes readiness after its socket is bound.
local function reportReady(game)
    local path = os.getenv("RPC_READY_FILE")
    if not path then return end
    local file = assert(io.open(path, "wb"))
    assert(file:write(game.id))
    assert(file:close())
end

local function startClient(config, mode, slot, name)
    local windowSlot = config.lan and mode == "client" and 0 or slot
    return process.start({
        mode, "--game", config.game, "--name", name, "--slot", tostring(windowSlot),
        "--host", config.host, "--port", tostring(config.port),
    })
end

local function running(clients)
    local active = false
    for index, child in ipairs(clients) do
        local status = child:status()
        if status and status ~= 0 then error(("Client %d exited with %d"):format(index, status)) end
        if not status then active = true end
    end
    return active
end

return function(game, config, mode)
    local server = Server.new(game, config)
    print(("RoleplayCity | %s | %s:%d | 60 Hz"):format(game.title, config.host, server.host:port()))
    io.flush()
    if mode == "server" then
        reportReady(game)
        return server:serve()
    end

    local clientMode = mode == "check" and "pair" or "client"
    local clients = {startClient(config, clientMode, 1, config.name)}
    local waiting = true
    server:serve(function()
        if waiting and server.sim.players[1] then
            waiting = false
            if config.lan then
                print("Client 1 connected. Ready for the second device.")
                io.flush()
            else
                clients[2] = startClient(config, clientMode, 2, "Mira")
            end
        end
        return running(clients)
    end)
end
