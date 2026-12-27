local Protocol = require("engine.protocol")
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
    if channel == Protocol.events then
        local id = tonumber(data:match("^welcome (%d+)$"))
        if id and id > 0 and id <= self.game.capacity then
            self.id, self.status = id, "Verbunden"
        elseif data == "rejected" then
            self:close("Spielpaket oder Version passt nicht")
        elseif self.id and self.game.environment and data:sub(1, 4) == "env " then
            local sample = self.game.environment.decode(data:sub(5), self.environment, clock.now())
            if sample then self.environment = sample end
        elseif self.id and self.inbox and data:sub(1, 4) == "app " then
            self.inbox:receive(data:sub(5), self.environment)
        end
    elseif channel == Protocol.movement then
        local snap = Protocol.readSnapshot(data, self.game)
        if not snap or snap.tick <= self.tick or not snap.players[self.id] then return end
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
    if not self.closed and clock.now() > self.deadline then self:close("Server nicht erreichbar") end
end

function Session:move(x, z, run)
    if not self.id then return end
    local now, data = clock.now(), Protocol.move(x, z, run)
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
