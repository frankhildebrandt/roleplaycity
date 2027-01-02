local Server = require("engine.server")
local Profiles = require("engine.profiles")

-- Keep named local profiles separate from all deployments with authenticated identities.
local function profileStore(game, config)
    local directory = os.getenv("RPC_PROFILES")
    if not directory then
        assert(not os.getenv("RPC_ADMISSIONS"), "Authenticated servers require RPC_PROFILES")
        if config.host ~= "127.0.0.1" then return Profiles.temporary(8 * game.capacity) end
        local home = os.getenv("LOCALAPPDATA") or os.getenv("HOME") or os.getenv("USERPROFILE")
        directory = assert(home, "Set RPC_PROFILES for this server") .. "/.roleplaycity/" .. game.id .. "/local"
    end
    assert(os.ensureDirectory(directory), "Cannot create profile directory")
    return Profiles.new(directory)
end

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
    if mode ~= "check" and game.profile then
        config.profiles = profileStore(game, config)
        config.characters = true
    end
    -- The check between two clients keeps its fixed sequence.
    if mode ~= "check" then math.randomseed(os.time() + math.floor(clock.now() * 1e6)) end
    if dedicated then config.database = require("engine.database").configured() end
    local server = Server.new(game, config)
    print(("RoleplayCity | %s | %s:%d | 60 Hz"):format(game.title, config.host, server.host:port()))
    io.flush()
    if mode == "server" then
        clock.watchShutdown()
        reportReady(game)
        return server:serve(function() return not clock.stopping() end)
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
