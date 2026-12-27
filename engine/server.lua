local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Server = {}
Server.__index = Server

function Server.new(game, config)
    local host = net.listen(config.host, config.port, game.capacity)
    return setmetatable({
        host = host, sim = Simulation.new(game), pending = {}, nextTick = clock.now(),
    }, Server)
end

function Server:receive(id, channel, data)
    local sim = self.sim
    local player = sim.players[id]
    if not player then
        if channel ~= Protocol.events or not self.pending[id] then return end
        local name = Protocol.readJoin(sim.game, data)
        if name and sim:join(id, name) then
            self.pending[id] = nil
            self.host:send(id, Protocol.events, true, "welcome " .. id)
        else
            self.host:send(id, Protocol.events, true, "rejected")
        end
    elseif channel == Protocol.movement then
        local move = Protocol.readMove(data)
        if move then sim:input(player, move) end
    elseif channel == Protocol.events and #data <= 32 then
        sim:action(player, data)
    elseif channel == Protocol.voice then
        sim:voice(player, data, function(listener, frame)
            self.host:send(listener, Protocol.voice, false, frame)
        end)
    end
end

function Server:poll(timeout)
    for i = 1, 512 do
        local event, id, channel, data = self.host:poll(i == 1 and timeout or 0)
        if event == "" then break end
        if event == "connect" then
            self.pending[id] = self.sim.tick + 300
        elseif event == "disconnect" then
            self.pending[id] = nil
            self.sim:leave(id)
        elseif event == "data" then
            self:receive(id, channel, data)
        end
    end
end

function Server:update()
    local now = clock.now()
    self.nextTick = math.max(self.nextTick, now - 0.1)
    local snapshot = false
    while self.nextTick <= now do
        self.sim:step()
        if self.sim.tick % 3 == 0 then snapshot = true end
        self.nextTick = self.nextTick + Simulation.dt
    end
    if snapshot then
        for id, deadline in pairs(self.pending) do
            if self.sim.tick >= deadline then
                self.host:disconnect(id)
                self.pending[id] = nil
            end
        end
        for id, player in pairs(self.sim.players) do
            self.host:send(id, Protocol.movement, false, Protocol.snapshot(self.sim, player))
        end
    end
    self.host:flush()
end

function Server.run(game, config)
    local server = Server.new(game, config)
    print(("RoleplayCity | %s | %s:%d | 60 Hz"):format(game.title, config.host, server.host:port()))
    io.flush()
    while true do
        local wait = math.max(0, math.min(16, math.ceil((server.nextTick - clock.now()) * 1000)))
        server:poll(wait)
        server:update()
    end
end

return Server
