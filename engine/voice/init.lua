local Voice = {}
Voice.__index = Voice

function Voice.new(devices)
    return setmetatable({devices = devices or audio, listeners = {}, muted = false}, Voice)
end

function Voice:stop()
    if self.mic then self.mic:close() end
    if self.pending then self.issue = nil end
    self.mic, self.encoder, self.pressed, self.pending = nil, nil, false, false
    self.localLevel = nil
end

-- Permission is requested only on a fresh push-to-talk press.
function Voice:capture(pressed, send)
    if not pressed then
        if self.pressed then self:stop() end
        return
    end
    if not self.pressed or self.pending then
        local status = self.devices.permission(not self.pressed)
        self.pressed, self.pending = true, status == "pending"
        if status ~= "granted" then
            self.issue = self.pending and "Mikrofon freigeben" or "Kein Mikrofonzugriff"
            return
        end
        self.issue = nil
        local device = self.devices.microphone()
        if not device:ready() then
            self.issue = "Kein Mikrofonzugriff"
            return
        end
        self.mic, self.encoder = device, opus.Encoder.new()
    end
    if not self.mic then return end
    for _ = 1, 5 do
        local pcm = self.mic:read()
        if not pcm then return end
        self.localLevel = opus.level(pcm)
        self.localTime = clock.now()
        send(self.encoder:encode(pcm))
    end
    self.mic:clear()
end

local function stereo(speaker, listener, yaw, gain)
    local x, z = speaker.x - listener.x, speaker.z - listener.z
    local offset = (x * math.cos(yaw) + z * math.sin(yaw)) / math.max(1, math.sqrt(x*x + z*z))
    return gain * math.sqrt(0.65 - 0.35 * offset), gain * math.sqrt(0.65 + 0.35 * offset)
end

function Voice:receive(speaker, listener, yaw, gain, packet)
    local left, right = stereo(speaker, listener, yaw, gain)
    self:play(speaker.id, left, right, packet)
end

-- A remote line has no world position and gets its own decoder and playback queue.
function Voice:direct(line, packet)
    self:play(0, 0.85, 0.85, packet, line)
end

function Voice:play(id, left, right, packet, line)
    if self.muted or not opus.valid(packet) then return end
    local track = self.listeners[id]
    if track and track.line ~= line then
        track.stream:close()
        track, self.listeners[id] = nil, nil
    end
    if not track then
        local stream = self.devices.speaker()
        if not stream:ready() then
            self.issue = "Keine Audioausgabe"
            return
        end
        track = {stream = stream, last = -1, line = line}
        self.listeners[id] = track
    end
    local now = clock.now()
    if now - track.last > 0.25 then
        track.decoder, track.startAt = opus.Decoder.new(), now + 0.04
        track.stream:pause(true)
    end
    local pcm = track.decoder:decode(packet)
    if not pcm then return end
    if track.stream:queued() > 5 then track.stream:clear() end
    if not track.stream:write(pcm, left, right) then self.issue = "Audioausgabe gestört" end
    track.last = now
    track.level = opus.level(pcm)
end

function Voice:level(id)
    local track = self.listeners[id]
    if not id then
        if self.localLevel and clock.now() - self.localTime < 0.1 then return self.localLevel end
    elseif track and clock.now() - track.last < 0.1 then
        return track.level
    end
    return 0
end

function Voice:playing(id)
    local track = self.listeners[id]
    return track and clock.now() - track.last < 0.22 or false
end

function Voice:update(players, line)
    for id, track in pairs(self.listeners) do
        local present = id == 0 and track.line == line or players[id]
        if self.muted or not present or clock.now() - track.last > 1 then
            track.stream:close()
            self.listeners[id] = nil
        elseif track.startAt and (track.stream:queued() >= 2 or clock.now() >= track.startAt) then
            track.stream:pause(false)
            track.startAt = nil
        end
    end
end

function Voice:close()
    self:stop()
    self:update({})
end

return Voice
