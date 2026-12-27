local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Admissions = require("engine.admissions")
local Server = {}
Server.__index = Server

function Server.new(game, config)
    local admissions = Admissions.new(config.host)
    local host = net.listen(config.host, config.port, game.capacity)
    local sim = Simulation.new(game)
    if game.environment then sim.environment = game.environment.new() end
    if game.service then
        sim.service = game.service.new(sim, function(id, message)
            host:send(id, Protocol.events, true, "app " .. message)
        end)
    end
    return setmetatable({
        host = host, sim = sim, admissions = admissions, pending = {}, nextTick = clock.now(), nextEnvironment = 0,
    }, Server)
end

function Server:receive(id, channel, data)
    local sim = self.sim
    local player = sim.players[id]
    if not player then
        if channel ~= Protocol.events or not self.pending[id] then return end
        local name = Protocol.readJoin(sim.game, data)
        if self.admissions and (not name or not self.admissions:allows(self, id, name)) then
            self.pending[id] = nil
            self.host:disconnect(id)
            return
        end
        if name and sim:join(id, name) then
            self.pending[id] = nil
            self.host:send(id, Protocol.events, true, "welcome " .. id)
            if sim.environment then
                self.host:send(id, Protocol.events, true, "env " .. sim.environment:packet())
            end
            if sim.service then sim.service:join(sim.players[id]) end
        else
            self.host:send(id, Protocol.events, true, "rejected")
        end
    elseif channel == Protocol.movement then
        local move = Protocol.readMove(data)
        if move then sim:input(player, move) end
    elseif channel == Protocol.events then
        if sim.service and #data <= 420 and data:sub(1, 4) == "app " then
            sim.service:receive(player, data:sub(5))
        elseif #data <= 32 then
            sim:action(player, data)
        end
    elseif channel == Protocol.voice then
        local packet, line = Protocol.readAudio(data)
        if not packet then return end
        sim:voice(player, packet, function(listener, frame)
            self.host:send(listener, Protocol.voice, false, frame)
        end, line)
    end
end

function Server:poll(timeout)
    for i = 1, 512 do
        local event, id, channel, data = self.host:poll(i == 1 and timeout or 0)
        if event == "" then break end
        if event == "connect" then
            local name = self.admissions and self.admissions:name(self.host, id)
            if self.admissions and not name then
                self.host:disconnect(id)
            else
                self.pending[id] = {deadline = self.sim.tick + 300, name = name}
            end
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
    if self.admissions then self.admissions:refresh(self, now) end
    self.nextTick = math.max(self.nextTick, now - 0.1)
    local snapshot = false
    while self.nextTick <= now do
        self.sim:step()
        if self.sim.tick % 3 == 0 then snapshot = true end
        self.nextTick = self.nextTick + Simulation.dt
    end
    if snapshot then
        if self.sim.environment and self.sim.count > 0 and now >= self.nextEnvironment then
            local packet = "env " .. self.sim.environment:packet()
            for id in pairs(self.sim.players) do self.host:send(id, Protocol.events, true, packet) end
            self.nextEnvironment = now + 0.5
        end
        for id, join in pairs(self.pending) do
            if self.sim.tick >= join.deadline then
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

function Server:serve(running)
    while not running or running() do
        local wait = math.max(0, math.min(16, math.ceil((self.nextTick - clock.now()) * 1000)))
        self:poll(wait)
        self:update()
    end
end

return Server
