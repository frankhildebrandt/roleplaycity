local Input = require("engine.voice.input")
local Track = require("engine.voice.track")
-- A phone on loudspeaker keeps its own queue next to the voice of its carrier.
local Voice = {phones = 1000}
Voice.__index = Voice

function Voice.new(devices)
    return setmetatable({
        devices = devices or audio, listeners = {}, muted = false, headphones = true,
        nearVolume = 1, callVolume = 1,
    }, Voice)
end

function Voice:stop()
    if self.mic then self.mic:close() end
    if self.pending then self.issue = nil end
    self.mic, self.input, self.requested, self.pending = nil, nil, false, false
end

-- Configuration alone never requests permission or opens the microphone.
function Voice:configure(mode, sensitivity)
    local threshold = mode == "auto" and Input.thresholdFor(sensitivity) or nil
    if self.threshold == threshold then return end
    self:stop()
    self.threshold = threshold
end

-- Request permission once per capture session, then poll a pending OS prompt.
local function open(voice, line)
    local status = voice.devices.permission(not voice.requested)
    voice.requested, voice.pending = true, status == "pending"
    if status ~= "granted" then
        voice.issue = voice.pending and "Mikrofon freigeben" or "Kein Mikrofonzugriff"
        return
    end
    local device = voice.devices.microphone()
    if not device:ready() then
        voice.issue = "Kein Mikrofonzugriff"
        return
    end
    voice.issue = nil
    voice.mic, voice.input = device, Input.new(line, voice.threshold)
end

-- Only an explicit opt-in and a live permission from the client allow hands-free capture.
function Voice:capture(pressed, send, permitted, line)
    if not pressed and not (self.threshold and permitted == true) then
        if self.requested then self:stop() end
        return
    end
    if not self.requested or self.pending then open(self, line) end
    if not self.mic then return end
    if self.input.line ~= line then
        self.mic:clear()
        self.input = Input.new(line, self.threshold)
        return
    end
    self.input:read(self.mic, pressed, send)
end

function Voice:transmitting()
    return self.input ~= nil and self.input.sentAt ~= nil and clock.now() - self.input.sentAt < 0.1
end

-- Rotate the world vector into camera space. Positive pitch looks down, positive azimuth is right.
-- A source replaces the speaker's own position when a loudspeaker in the world carries the voice.
function Voice:receive(speaker, listener, camera, gain, packet, sequence, rise, muffle, source)
    local track = self:track(speaker.id, packet)
    if not track then return end
    local from = source or speaker
    local dx, dz = from.x - listener.x, from.z - listener.z
    local c, s = math.cos(camera.yaw), math.sin(camera.yaw)
    local right, front = dx*c + dz*s, dx*s - dz*c
    c, s = math.cos(camera.pitch or 0), math.sin(camera.pitch or 0)
    local forward, up = front*c - (rise or 0)*s, front*s + (rise or 0)*c
    local azimuth = math.atan2(right, forward)
    local elevation = math.atan2(up, math.sqrt(right*right + forward*forward))
    local sound = {gain = gain * self.nearVolume, azimuth = azimuth, elevation = elevation, muffle = muffle,
                   tone = source and (muffle or 0) == 0 and source.tone or nil,
                   spatial = self.headphones and self.devices.binaural, filter = self.devices.tone}
    if not track:play(packet, sequence, sound) then
        self.issue = "Audioausgabe gestört"
    end
end

-- A remote line has no world position and gets its own decoder and playback queue. The place says where the
-- device sits on the listener's body and how it sounds. Without one the voice is centred and unfiltered.
-- Everyone on a shared radio channel keeps a queue under the negative player number.
function Voice:direct(line, packet, sequence, place, id)
    local track = self:track(id and -id or 0, packet, line)
    place = place or {}
    local sound = {gain = 0.85 * (place.gain or 1) * self.callVolume, tone = place.tone, filter = self.devices.tone,
                   left = place.left, right = place.right, azimuth = place.azimuth, elevation = place.elevation,
                   spatial = place.azimuth and self.headphones and self.devices.binaural}
    if track and not track:play(packet, sequence, sound) then
        self.issue = "Audioausgabe gestört"
    end
end

function Voice:track(id, packet, line)
    if self.muted or not opus.valid(packet) then return end
    local track = self.listeners[id]
    if track and track.line == line then return track end
    if track then track.stream:close() end
    self.listeners[id] = nil
    local stream = self.devices.speaker()
    if not stream:ready() then
        self.issue = "Keine Audioausgabe"
        return
    end
    self.listeners[id] = Track.new(stream, line)
    return self.listeners[id]
end

function Voice:level(id)
    local track = self.listeners[id]
    if not id then
        if self:transmitting() then return self.input.level end
    elseif track and clock.now() - track.last < 0.1 then
        return track.level
    end
    return 0
end

function Voice:playing(id)
    local track = self.listeners[id]
    return track and clock.now() - track.last < 0.22 or false
end

function Voice:update(players, line, radio)
    for id, track in pairs(self.listeners) do
        local present = id == 0 and track.line == line or id < 0 and radio
            or players[id > Voice.phones and id - Voice.phones or id]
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
