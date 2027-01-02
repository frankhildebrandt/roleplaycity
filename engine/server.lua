local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Admissions = require("engine.admissions")
local Faults = require("engine.faults")
local Journal = require("engine.journal")
local Stays = require("engine.stays")
local Server = {}
Server.__index = Server

function Server.new(game, config)
    local admissions = Admissions.new(config.host)
    local host = net.listen(config.host, config.port, game.capacity)
    local sim = Simulation.new(game, config.profiles)
    if game.replication then sim.replication = game.replication.sender(sim.world) end
    if game.environment then sim.environment = game.environment.new() end
    if game.service then
        sim.service = game.service.new(sim, function(id, message)
            host:send(id, Protocol.events, true, "app " .. message)
        end, config.database)
    end
    sim.open = not admissions
    local grants = admissions and sim.service and require("engine.grants").new(net.grants and net.grants())
    if grants then sim.service.grants = grants end
    local journal = Journal.new(admissions and net.journal and net.journal())
    if sim.service then sim.service.journal = journal end
    local admin = admissions and config.characters and game.admin
    local packages = admin and game.packages and config.profiles and config.profiles.directory
        and require("engine.packages.server").new(game.packages, config.profiles.directory)
    return setmetatable({
        host = host, sim = sim, database = config.database, admissions = admissions, pending = {}, nextTick = clock.now(), nextEnvironment = 0,
        characters = config.characters and game.characters,
        admin = admin, packages = packages, grants = grants, faults = Faults.new(),
        journal = journal, stays = Stays.new(journal), tickets = admissions and game.tickets and game.tickets.new(journal),
        photos = admin and require("engine.photos.server").new(net.pictures and net.pictures()),
    }, Server)
end

function Server:profile(id, status)
    local text = self.characters.packet(self.sim.players[id], status)
    self.host:send(id, Protocol.events, true, text)
end

-- Without managed characters everybody may act right away.
function Server:ready(player)
    return not self.characters or self.characters.ready(player)
end

-- Only trusted gateway records may grant an account operation.
function Server:character(id, data)
    local player = self.sim.players[id]
    if self.admissions then
        local name, reset, roles = self.admissions:name(self.host, id)
        if name ~= player.name then return end
        player.resetGranted, player.teamRoles = reset, roles
    end
    self:profile(id, self.characters.request(self.sim, player, data))
    if self.admin then self.admin.sync(self, self.sim.players[id]) end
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
        if name and self.faults:barred(name, clock.now()) then
            self.pending[id] = nil
            self.host:disconnect(id)
            return
        end
        if name and sim:join(id, name) then
            self.pending[id] = nil
            sim.players[id].snapshots = Snapshots.new()
            self.host:send(id, Protocol.events, true, "welcome " .. id .. (self.characters and " managed" or ""))
            local joined = sim.players[id]
            if self.admissions then
                local identity, grant, roles = self.admissions:name(self.host, id)
                if identity == name then joined.resetGranted, joined.teamRoles = grant, roles end
            end
            if self.characters then
                self.characters.join(joined, self.admissions and sim.service)
                if sim.world.occupants then sim.world.occupants:update(joined) end
                self:profile(id, "ready")
            end
            if sim.environment then
                self.host:send(id, Protocol.events, true, "env " .. sim.environment:packet())
            end
            if sim.service then sim.service:join(sim.players[id]) end
            if self.admin then self.admin.sync(self, joined) end
            if self.packages then self.packages:join(self.host, id) end
            self.stays:arrive(joined)
        else
            self.host:send(id, Protocol.events, true, "rejected")
        end
    elseif channel == Protocol.movement then
        local move, ack, stamp = Protocol.readMove(data)
        if ack then player.snapshots:ack(ack) end
        if move and self:ready(player) then sim:input(player, move, stamp) end
    elseif channel == Protocol.events then
        if self.characters and #data <= Protocol.requestLimit and (data:sub(1, 3) == "ch:" or data:sub(1, 6) == "start "
                or data:sub(1, 6) == "reset " or data:sub(1, 6) == "agree ") then
            return self:character(id, data)
        end
        if not self:ready(player) then return end
        if self.tickets and data:sub(1, 7) == "ticket " then
            self.tickets:receive(self, player, data:sub(8), clock.now())
        elseif self.photos and data:sub(1, 6) == "photo " then
            self.photos:receive(self, player, data:sub(7), clock.now())
        elseif self.packages and data:sub(1, 7) == "deploy " then
            if #data <= require("engine.packages.recipe").limit + 24 and self.admin.authorize(self, player) then
                self.packages:receive(self, player, data:sub(8))
            end
        elseif data:sub(1, 10) == "app admin " then
            if self.admin and #data <= 66 then self.admin.receive(self, player, data:sub(11)) end
        elseif sim.service and #data <= Protocol.serviceLimit and data:sub(1, 4) == "app " then
            sim.service:receive(player, data:sub(5))
        elseif #data <= Protocol.stateLimit then
            local accepted = sim:action(player, data)
            if sim.service and sim.service.result then sim.service:result(player, data, accepted) end
        end
    elseif channel == Protocol.voice then
        if not self:ready(player) then return end
        local packet, line, sequence = Protocol.readAudio(data)
        if not packet then return end
        sim:voice(player, packet, function(listener, frame)
            self.host:send(listener, Protocol.voice, false, frame)
        end, line, sequence)
    end
end

function Server:handle(event, id, channel, data)
    if event == "connect" then
        local name = self.admissions and self.admissions:name(self.host, id)
        if self.admissions and not name then
            self.host:disconnect(id)
        else
            self.pending[id] = {deadline = self.sim.tick + 300, name = name}
        end
    elseif event == "disconnect" then
        self:leave(id, channel)
    elseif event == "data" then
        self:receive(id, channel, data)
    end
end

function Server:leave(id, reason)
    self.pending[id] = nil
    self.stays:depart(self.sim.players[id], reason)
    self.sim:leave(id)
end

-- A Lua error while handling a message only ends the connection it came from.
function Server:expel(id, trace, data)
    local now, player = clock.now(), self.sim.players[id]
    local name = player and player.name or self.pending[id] and data and Protocol.readJoin(self.sim.game, data)
    self.faults:report(trace, now)
    if name then self.faults:blame(name, now) end
    self.pending[id] = nil
    self.stays:depart(player, "fault")
    self.sim:expel(id, name)
    self.host:disconnect(id)
end

function Server:poll(timeout)
    for i = 1, 512 do
        local event, id, channel, data = self.host:poll(i == 1 and timeout or 0)
        if event == "" then break end
        local ok, trace = xpcall(self.handle, Faults.trace, self, event, id, channel, data)
        if not ok then self:expel(id, trace, data) end
    end
end

function Server:update()
    local now = clock.now()
    if self.admissions then self.admissions:refresh(self, now) end
    if self.photos then self.photos:update(self, now) end
    if self.grants then self.grants:update(now) end
    if self.tickets then self.tickets:update(self, now) end
    self.journal:update(now)
    if self.database then self.database:update() end
    self.nextTick = math.max(self.nextTick, now - 0.1)
    local snapshot, objects = false, false
    while self.nextTick <= now do
        self.sim:step()
        if self.sim.tick % Protocol.interval == 0 then snapshot = true end
        if self.sim.tick % 3 == 0 then objects = true end
        self.nextTick = self.nextTick + Simulation.dt
    end
    if objects and self.sim.replication then
        self.sim.replication:step(self.sim.tick, self.sim.players, function(id, data, reliable)
            self.host:send(id, reliable and Protocol.events or Protocol.movement, reliable, data)
        end)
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
        local rows = Protocol.rows(self.sim)
        for id, player in pairs(self.sim.players) do
            player.snapshots:encode(self.sim, player, rows, function(data, reliable)
                self.host:send(id, reliable and Protocol.events or Protocol.movement, reliable, data)
            end)
        end
    end
    self.host:flush()
end

function Server:turn()
    local wait = math.max(0, math.min(16, math.ceil((self.nextTick - clock.now()) * 1000)))
    self:poll(wait)
    self:update()
end

-- Call a method and log a Lua error instead of passing it on. Returns whether it got through, and its result.
function Server:attempt(part, method, ...)
    local ok, result = xpcall(part[method], Faults.trace, part, ...)
    if not ok then Faults.write(result) end
    return ok, ok and result
end

-- Everybody who is still here leaves with the server.
function Server:farewell()
    for _, player in pairs(self.sim.players) do self.stays:depart(player, "restart") end
    self.journal:flush(1.5)
end

-- An error in the simulation has no single culprit and ends the server. Like every other end it first writes everything
-- that lasts, and no part that fails keeps the next one from being written.
function Server:serve(running)
    local sound = true
    while sound and (not running or running()) do sound = self:attempt(self, "turn") end
    local service, database = self.sim.service, self.database
    local _, saved = self:attempt(self.sim, "flush")
    local observed = not (service and service.flush) or self:attempt(service, "flush")
    local written = not database or select(2, self:attempt(database, "flush", 5))
    self:attempt(self, "farewell")
    assert(sound and observed, "The server ended after a Lua error")
    assert(written, "Could not write all changes to the database during shutdown")
    assert(saved, "Could not save all character profiles during shutdown")
end

return Server
