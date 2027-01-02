local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Traffic = require("engine.client.traffic")
local Session = {}
Session.__index = Session

-- A reserved link keeps its port for every session of this client.
function Session.new(game, config)
    local join, link = Protocol.join(game, config.name), config.link
    if link then link:connect() end
    local host = link or net.connect(config.host, config.port)
    return setmetatable({
        host = host, link = link, traffic = Traffic.new(host), game = game, join = join, nextMove = 0,
        inbox = game.inbox and game.inbox.new(), tickets = game.tickets and game.tickets.sender(),
        photos = game.admin and require("engine.photos.client").new(),
        packages = game.packages and require("engine.packages.client").new(game.packages),
        deadline = clock.now() + 6, status = "Verbinde ...", tick = -1, count = 0, players = {}, open = {},
    }, Session)
end

-- The server logs the code: 1 for a player who leaves, 2 for a silent server, 3 for data nobody can read.
function Session:close(reason, code)
    if self.packages then self.packages:disconnect() end
    self.host:disconnect(1, code or 3)
    if self.link then self.link:hold() end
    self.id, self.closed, self.status = nil, true, reason
    if self.photos then self.photos:update(self, clock.now()) end
    if self.tickets then self.tickets:update(self, clock.now()) end
end

function Session:receive(channel, data, onVoice)
    if self.replication and (channel == Protocol.events or channel == Protocol.movement)
        and data:sub(1, 4) == "obj " then
        if self.tape then self.tape:object(data) else self.replication:receive(data) end
        return
    end
    local initial = channel == Protocol.events and data:sub(1, 2) == "F "
    if self.id and (initial or channel == Protocol.movement) then
        self.snapshots = self.snapshots or Snapshots.new()
        local snap = self.snapshots:decode(data, self.game, self.id, self.tick)
        if not snap then return end
        self.players, self.open = snap.players, snap.open
        self.tick, self.count = snap.tick, snap.count
        if self.tape then self.tape:snapshot(snap) end
        self.traffic.snapshots = self.traffic.snapshots + 1
        self.deadline = clock.now() + 5
        if initial then self:acknowledge(true) end
    elseif channel == Protocol.events then
        local managed = data:match("^welcome (%d+) managed$")
        local id = tonumber(managed or data:match("^welcome (%d+)$"))
        if id and id > 0 and id <= self.game.capacity then
            self.managed = managed ~= nil
            self.id, self.status = id, "Verbunden"
        elseif self.managed and self.game.characters and data:sub(1, 8) == "profile " then
            local profile = self.game.characters.parse(data)
            if not profile then return self:close("Ungültiges Charakterprofil") end
            self.profile = profile
            if profile.status == "reset" and self.inbox then
                if self.packages then self.packages:disconnect() end
                local previous = self.inbox
                self.inbox = self.game.inbox.new()
                self.inbox:inherit(previous)
                if previous.ink then self.inbox.ink[self.id] = previous.ink[self.id] end
                if previous.streams then self.inbox.streams[self.id] = previous.streams[self.id] end
            end
        elseif data == "rejected" then
            self:close("Spielpaket oder Version passt nicht")
        elseif self.id and self.game.environment and data:sub(1, 4) == "env " then
            local sample = self.game.environment.decode(data:sub(5), self.environment, clock.now())
            if sample then self.environment = sample end
        elseif self.id and self.photos and data:sub(1, 6) == "photo " then
            self.photos:receive(data:sub(7), clock.now())
        elseif self.id and self.tickets and data:sub(1, 7) == "ticket " then
            self.tickets:receive(data:sub(8), clock.now())
        elseif self.id and self.packages and data:sub(1, 6) == "packs " then
            self.packages:receive(data:sub(7))
        elseif self.id and self.packages and data:sub(1, 10) == "packreply " then
            self.packages:reply(data:sub(11))
        elseif self.id and self.inbox and data:sub(1, 4) == "app " then
            self.inbox:receive(data:sub(5), self.environment)
        end
    elseif channel == Protocol.voice and onVoice and #data > 3 then
        local id, volume = data:byte(1, 2)
        if id == 0 then
            local packet, line, sequence = Protocol.readAudio(data)
            if line and line == self:line() then onVoice(0, 1, packet, line, sequence) end
        elseif id == 255 then
            if volume ~= self.id then onVoice(volume, 1, data:sub(4), Protocol.radio, data:byte(3)) end
        elseif id == 254 then
            local gain, sequence = data:byte(3, 4)
            if volume ~= self.id and self.players[volume] and #data > 4 then
                onVoice(volume, gain / 255, data:sub(5), Protocol.phone, sequence)
            end
        elseif id ~= self.id and self.players[id] then
            onVoice(id, volume / 255, data:sub(4), nil, data:byte(3))
        end
    end
end

-- A quiet client can confirm receipt with the sequence alone.
function Session:acknowledge(reliable)
    self.host:send(1, Protocol.movement, reliable or false, Protocol.receipt(self.tick))
    self.ackDue = nil
end

function Session:poll(onVoice)
    if self.closed then return end
    local previous = self.tick
    for _ = 1, 256 do
        local event, _, channel, data = self.host:poll(0)
        if event == "" then break end
        if event == "connect" then
            self.host:send(1, Protocol.events, true, self.join)
        elseif event == "disconnect" then
            self:close("Verbindung getrennt")
        elseif event == "data" then
            self:receive(channel, data, onVoice)
        end
    end
    local now = clock.now()
    self.traffic:update(now)
    if self.inbox and self.inbox.flush then self.inbox:flush() end
    if self.photos then self.photos:update(self, now) end
    if self.tickets then self.tickets:update(self, now) end
    if self.id and self.tick > previous then
        if previous < 0 then self.nextMove = 0 end
        self.ackDue = self.ackDue or now + 1 / 12
    end
    if self.id and self.ackDue and now >= self.ackDue then self:acknowledge() end
    if not self.closed and now > self.deadline then self:close("Server nicht erreichbar", 2) end
end

-- Repeat a changed input for two more ticks before going to 15 Hz. Only small steering corrections may wait. With a
-- stamp somebody drives, and the server also needs to hear that the pedals are free.
function Session:move(x, z, run, control, stamp)
    if not self.id then return end
    local now, data = clock.now(), Protocol.move(x, z, run, control)
    local changed = data ~= self.previousMove
    if not changed and now + 1e-8 < self.nextMove then return end
    if changed and self.previousMove and now < self.lastMove + 1 / 60 and
       self.run == run and self.control == control and (x ~= 0 or z ~= 0) and
       (self.x ~= 0 or self.z ~= 0) and (x - self.x)^2 + (z - self.z)^2 < 0.04 then return end
    if not changed and not stamp and self.retry == 0 and x == 0 and z == 0 and not run and not control then
        if self.ackDue then self:acknowledge() end
        self.nextMove = now + 1 / 15
        return
    end
    self.x, self.z, self.run, self.control = x, z, run, control
    self.previousMove, self.lastMove = data, now
    self.retry = changed and 2 or math.max(0, self.retry - 1)
    self.nextMove = now + (self.retry > 0 and 1 / 60 or 1 / 15)
    if stamp then data = data .. string.char(stamp) end
    if self.tick >= 0 then
        data = data .. Protocol.receipt(self.tick)
        self.ackDue = nil
    end
    self.host:send(1, Protocol.movement, false, data)
end

function Session:action(action)
    if self.id then self.host:send(1, Protocol.events, true, action) end
end

function Session:line()
    if self.id and self.inbox then return self.inbox.line end
end

function Session:voice(frame, sequence, line)
    if self.id then self.host:send(1, Protocol.voice, false, Protocol.audio(frame, line or self:line(), sequence)) end
end

return Session
