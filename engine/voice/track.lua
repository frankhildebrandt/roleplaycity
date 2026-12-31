local Track = {}
Track.__index = Track

function Track.new(stream, line)
    return setmetatable({stream = stream, last = -1, line = line}, Track)
end

-- A device without a direction plays on fixed sides. A stereo speaker pair uses level panning without headphone filtering.
-- Once a voice has been coloured, its filter keeps running so that it can fade back to the clear signal.
function Track:write(pcm, sound)
    local gain, azimuth, elevation = sound.gain, sound.azimuth, sound.elevation
    local muffle = sound.muffle or 0
    if sound.filter and (sound.tone or muffle > 0) and not self.tone then self.tone = sound.filter() end
    if self.tone then pcm = self.tone:render(pcm, sound.tone or "room", muffle) end
    if not azimuth then return self.stream:write(pcm, gain * (sound.left or 1), gain * (sound.right or 1)) end
    if self.filter then
        return self.stream:writeStereo(self.filter:render(pcm, gain, azimuth, elevation))
    end
    local offset = math.sin(azimuth) * math.cos(elevation)
    return self.stream:write(pcm, gain * math.sqrt(0.65 - 0.35*offset), gain * math.sqrt(0.65 + 0.35*offset))
end

-- A new spurt has no preceding audio. Only bridge short losses inside an existing one.
function Track:play(packet, sequence, sound)
    local now = clock.now()
    local idle = now - self.last > 0.25
    local fresh = idle or sequence == 0
    if not fresh and sequence and sequence == self.sequence then return true end
    local missing = not fresh and sequence and self.sequence and (sequence - self.sequence - 1) % 255 or 0
    if fresh or missing > 2 then
        self.decoder, self.filter, self.tone, missing = opus.Decoder.new(), nil, nil, 0
    end
    if idle then
        self.startAt = now + 0.04
        self.stream:pause(true)
        self.stream:clear()
    end
    if not sound.spatial then self.filter = nil
    elseif self.filter == nil then self.filter = sound.spatial() or false end
    local queued = self.stream:queued()
    if queued > 5 then self.stream:clear() end
    for _ = 1, missing do
        local pcm = self.decoder:conceal()
        if pcm and queued + missing <= 4 and not self:write(pcm, sound) then return false end
    end
    local pcm = self.decoder:decode(packet)
    if not pcm then return true end
    self.last, self.sequence, self.level = now, sequence, opus.level(pcm)
    return self:write(pcm, sound)
end

return Track
