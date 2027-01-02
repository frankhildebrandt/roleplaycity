local World = require("engine.world")
local Interest = require("engine.interest")
local Protocol = require("engine.protocol")
local ProfileSessions = require("engine.profile_sessions")
local Simulation = {}
Simulation.__index = Simulation
Simulation.dt = 1 / 60

function Simulation.new(game, profiles)
    local self = setmetatable({
        game = game, world = World.new(game.layout), interest = Interest.new(game.layout.size),
        profiles = ProfileSessions.new(game, profiles, Simulation.dt),
        players = {}, present = {}, unseen = {}, count = 0, tick = 0, arrivals = 0,
    }, Simulation)
    if game.prepare then game.prepare(self.world, self.present, game.radius) end
    return self
end

-- The figure an account starts with. Without a service that knows several it has the name of the account.
local function lead(self, account)
    return self.service and self.service.lead and self.service:lead(account) or account
end

-- Every figure that enters gets the next number, also the same one when it comes back.
local function number(self, player)
    self.arrivals = self.arrivals + 1
    player.arrival = self.arrivals
end

-- "players" holds a figure for each connection, "present" only those who stand in the world and "unseen" the hidden ones. Doors, vehicles and everybody
-- else react to these alone.
function Simulation:join(id, name)
    if self.players[id] or self.count >= self.game.capacity then return end
    if self.count == 0 and self.game.updateDoors then
        self.game.updateDoors(self.world, self.present, 0, self.game.radius)
    end
    local player = self.game.spawn(id, lead(self, name))
    player.account = name
    if self.profiles and not self.profiles:join(self, player) then return end
    if self.game.arrive then self.game.arrive(self.world, player, self.present) end
    player.voiceBudget = 6
    number(self, player)
    self.players[id], self.present[id] = player, player
    self.interest:update(player)
    self.count = self.count + 1
    return player
end

-- Put another figure in the place of the one this connection has played. With a status its owner learns of the change
-- between the farewell of the old figure and everything the service sends about the new one.
function Simulation:replace(player, fresh, status)
    if self.game.depart then self.game.depart(self.world, player) end
    for _, key in ipairs({"account", "snapshots", "voiceBudget", "teamRoles", "resetGranted", "nextEdit"}) do
        fresh[key] = player[key]
    end
    if self.service then self.service:leave(player) end
    number(self, fresh)
    self.interest:remove(player)
    self.players[player.id], self.present[player.id], self.unseen[player.id] = fresh, fresh, nil
    self.interest:update(fresh)
    if status and self.introduce then self.introduce(fresh.id, status) end
    if self.service then self.service:join(fresh) end
end

-- Take a figure out of the world while its connection goes on, or bring it back. Nobody sees, hears or touches somebody
-- hidden, who still sees and hears everybody else.
function Simulation:hide(player, hidden)
    player.hidden = hidden or nil
    self.present[player.id], self.unseen[player.id] = not hidden and player or nil, hidden and player or nil
    self.interest:update(player)
    if self.world.occupants then self.world.occupants:update(player) end
end

function Simulation:leave(id)
    local player = self.players[id]
    if not player then return end
    if self.replication then self.replication:leave(id) end
    if self.game.depart then self.game.depart(self.world, player) end
    if self.profiles then self.profiles:leave(player) end
    if self.service then self.service:leave(player) end
    self.interest:remove(player)
    self.players[id], self.present[id], self.unseen[id] = nil, nil, nil
    self.count = self.count - 1
end

-- Remove a player after a Lua error in one of their messages, or free the name of somebody whose join failed. The state in
-- memory may be half changed, so the last saved one stays. Every completed deal is already part of it.
function Simulation:expel(id, name)
    local player = self.players[id]
    if not player then
        for _, other in pairs(self.players) do if other.account == name then return end end
        return self.profiles and name and self.profiles:release(lead(self, name))
    end
    player.discarded = true
    if pcall(self.leave, self, id) then return end
    if self.profiles then pcall(self.profiles.leave, self.profiles, player) end
    if self.service then pcall(self.service.leave, self.service, player) end
    pcall(self.interest.remove, self.interest, player)
    self.players[id], self.present[id], self.unseen[id], self.count = nil, nil, nil, self.count - 1
end

function Simulation:flush()
    return not self.profiles or self.profiles:flush(self.players)
end

function Simulation:input(player, move, stamp)
    player.move, player.lastInput, player.stamp = move, self.tick, stamp
end

function Simulation:step()
    self.tick = self.tick + 1
    if self.game.beforeStep then self.game.beforeStep(self.world, self.present, self.tick, self.dt, self.environment) end
    if self.game.updateDoors then self.game.updateDoors(self.world, self.present, self.dt, self.game.radius) end
    for _, player in pairs(self.players) do
        if player.lastInput and self.tick - player.lastInput > 15 then player.move = nil end
        player.voiceBudget = math.min(6, player.voiceBudget + 50 * self.dt)
        self.game.step(self.world, player, player.move, self.dt)
        self.interest:update(player)
        if self.world.occupants then self.world.occupants:update(player) end
    end
    if self.game.afterStep then self.game.afterStep(self.world, self.present, self.dt) end
    if self.profiles then self.profiles:step(self) end
    if self.service and self.tick % 6 == 0 then self.service:update() end
    if self.tick % 120 == 0 then self.world.grid:prune(self.players, 2) end
end

function Simulation:action(player, action)
    if not self.game.action or self.tick < (player.nextAction or 0) then return false end
    if not self.game.action(self.world, player, self.present, action) then return false end
    self.interest:update(player)
    if self.world.occupants then self.world.occupants:update(player) end
    player.nextAction = self.tick + 8
    return true
end

-- Never route a stale direct frame to the room, or a room frame to a new line.
function Simulation:voice(speaker, packet, deliver, line, sequence)
    local voice = self.game.voice
    if not voice or speaker.hidden or speaker.voiceBudget < 1 or not opus.valid(packet) then return end
    speaker.voiceBudget = speaker.voiceBudget - 1
    if line == Protocol.radio then return self:broadcast(speaker, packet, deliver, sequence) end
    local route, peer
    if self.service then route, peer = self.service:line(speaker) end
    if line ~= route then return end
    if line then
        deliver(peer, Protocol.audio(packet, line, sequence))
        if not self.service.public then return end
        local far = self.players[peer]
        if far and self.service:public(far) then self:aloud(far, speaker, packet, deliver, sequence) end
        if not self.service:public(speaker) then return end
    end
    self:around(speaker, voice.range(speaker), peer, voice.gain, function(listener, gain)
        deliver(listener, string.char(speaker.id, gain, sequence or 0) .. packet)
    end)
end

-- Everybody who hears something at this place, except for the source and one player who hears it another way.
function Simulation:around(source, range, except, loudness, hear)
    local function reach(listener)
        if listener == source or listener.id == except or (listener.managed and not listener.created) then return end
        local gain = math.floor(loudness(self.world, source, listener) * 255 + 0.5)
        if gain > 0 then hear(listener.id, math.min(255, gain)) end
    end
    self.interest:near(source, range, reach)
    for _, listener in pairs(self.unseen) do reach(listener) end
end

function Simulation:aloud(carrier, speaker, packet, deliver, sequence)
    local voice = self.game.voice
    self:around(carrier, voice.phone, speaker.id, voice.aloud, function(listener, gain)
        deliver(listener, Protocol.aloud(carrier.id, gain, packet, sequence))
    end)
end

-- Only the server decides who carries a radio and which channel it is tuned to.
function Simulation:broadcast(speaker, packet, deliver, sequence)
    local radio = self.game.radio
    local channel = radio and radio.channel(speaker)
    if not channel then return end
    local frame = Protocol.relay(speaker.id, packet, sequence)
    for id, listener in pairs(self.players) do
        if listener ~= speaker and (not listener.managed or listener.created) and radio.channel(listener) == channel then
            deliver(id, frame)
        end
    end
end

return Simulation
