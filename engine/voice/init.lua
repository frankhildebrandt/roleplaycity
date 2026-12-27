local Voice = {}
Voice.__index = Voice

function Voice.new(devices)
    return setmetatable({devices = devices or audio, listeners = {}, muted = false}, Voice)
end

function Voice:stop()
    if self.mic then self.mic:close() end
    self.mic, self.encoder, self.pressed = nil, nil, false
end

-- Permission is requested only on a fresh push-to-talk press.
function Voice:capture(pressed, send)
    if not pressed then
        if self.pressed then self:stop() end
        return
    end
    if not self.pressed then
        self.pressed, self.issue = true, nil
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
    if self.muted or not opus.valid(packet) then return end
    local track = self.listeners[speaker.id]
    if not track then
        local stream = self.devices.speaker()
        if not stream:ready() then
            self.issue = "Keine Audioausgabe"
            return
        end
        track = {decoder = opus.Decoder.new(), stream = stream, last = clock.now()}
        self.listeners[speaker.id] = track
    end
    local pcm = track.decoder:decode(packet)
    if not pcm then return end
    local left, right = stereo(speaker, listener, yaw, gain)
    if track.stream:queued() > 5 then track.stream:clear() end
    if not track.stream:write(pcm, left, right) then self.issue = "Audioausgabe gestört" end
    track.last = clock.now()
end

function Voice:playing(id)
    local track = self.listeners[id]
    return track and clock.now() - track.last < 0.22 or false
end

function Voice:update(players)
    for id, track in pairs(self.listeners) do
        if self.muted or not players[id] or clock.now() - track.last > 1 then
            track.stream:close()
            self.listeners[id] = nil
        end
    end
end

function Voice:close()
    self:stop()
    self:update({})
end

return Voice
