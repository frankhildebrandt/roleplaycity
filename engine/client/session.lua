local Protocol = require("engine.protocol")
local Snapshots = require("engine.snapshots")
local Session = {}
Session.__index = Session

function Session.new(game, config)
    local join = Protocol.join(game, config.name)
    return setmetatable({
        host = net.connect(config.host, config.port), game = game, join = join, nextMove = 0,
        inbox = game.inbox and game.inbox.new(),
        deadline = clock.now() + 6, status = "Verbinde ...", tick = -1, count = 0, players = {}, open = {},
    }, Session)
end

function Session:close(reason)
    self.host:disconnect(1)
    self.id, self.closed, self.status = nil, true, reason
end

function Session:receive(channel, data, onVoice)
    if self.replication and (channel == Protocol.events or channel == Protocol.movement)
        and data:sub(1, 4) == "obj " then
        self.replication:receive(data)
        return
    end
    if channel == Protocol.events then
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
                local number, ink = self.inbox.number, self.inbox.ink
                self.inbox = self.game.inbox.new()
                self.inbox.number, self.inbox.ink = number, ink
            end
        elseif data == "rejected" then
            self:close("Spielpaket oder Version passt nicht")
        elseif self.id and self.game.environment and data:sub(1, 4) == "env " then
            local sample = self.game.environment.decode(data:sub(5), self.environment, clock.now())
            if sample then self.environment = sample end
        elseif self.id and self.inbox and data:sub(1, 4) == "app " then
            self.inbox:receive(data:sub(5), self.environment)
        end
    elseif channel == Protocol.movement and self.id then
        self.snapshots = self.snapshots or Snapshots.new()
        local snap = self.snapshots:decode(data, self.game, self.id, self.tick)
        if not snap then return end
        self.players, self.open = snap.players, snap.open
        self.tick, self.count = snap.tick, snap.count
        self.deadline = clock.now() + 5
    elseif channel == Protocol.voice and onVoice and #data > 2 then
        local id, volume = data:byte(1, 2)
        if id == 0 then
            local packet, line = Protocol.readAudio(data)
            if line and line == self:line() then onVoice(0, 1, packet, line) end
        elseif id ~= self.id and self.players[id] then
            onVoice(id, volume / 255, data:sub(3))
        end
    end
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
    if self.id and self.tick > previous then
        self.host:send(1, Protocol.movement, false, "A " .. self.tick)
    end
    if not self.closed and clock.now() > self.deadline then self:close("Server nicht erreichbar") end
end

function Session:move(x, z, run, control)
    if not self.id then return end
    local now, data = clock.now(), Protocol.move(x, z, run, control)
    if data == self.previousMove and now < self.nextMove then return end
    self.previousMove, self.nextMove = data, now + 1 / 30
    self.host:send(1, Protocol.movement, false, data)
end

function Session:action(action)
    if self.id then self.host:send(1, Protocol.events, true, action) end
end

function Session:line()
    if self.id and self.inbox then return self.inbox.line end
end

function Session:voice(frame)
    if self.id then self.host:send(1, Protocol.voice, false, Protocol.audio(frame, self:line())) end
end

return Session
