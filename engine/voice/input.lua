local Input = {}
Input.__index = Input

-- Normalized RMS, roughly -28 to -44 dBFS. Each Opus frame spans 20 ms.
local thresholds = {0.040, 0.025, 0.016, 0.010, 0.006}
local leadFrames, tailFrames = 3, 12
local burstLimit = 6

function Input.thresholdFor(sensitivity)
    return thresholds[sensitivity] or thresholds[3]
end

function Input.new(line, threshold)
    return setmetatable({line = line, threshold = threshold, lead = {}, remaining = 0}, Input)
end

-- Quieter syllables can sustain an open gate without triggering it from silence.
function Input:audible(level)
    local threshold = self.remaining > 0 and self.threshold * 0.6 or self.threshold
    if level >= threshold then
        self.remaining = tailFrames
    elseif self.remaining > 0 then
        self.remaining = self.remaining - 1
    else
        return false
    end
    return true
end

function Input:buffer(pcm)
    self.encoder, self.sentAt = nil, nil
    if #self.lead == leadFrames then table.remove(self.lead, 1) end
    self.lead[#self.lead + 1] = pcm
end

-- A fresh encoder cannot carry speech from the other side of a call or a closed gate.
function Input:emit(pcm, send)
    if not self.encoder then self.encoder, self.sequence = opus.Encoder.new(), 0 end
    send(self.encoder:encode(pcm), self.sequence)
    self.sequence = self.sequence % 255 + 1
end

-- Encode the onset in chronological order and count it towards the server's burst limit.
function Input:send(pcm, level, send)
    local count = #self.lead + 1
    for _, frame in ipairs(self.lead) do self:emit(frame, send) end
    if #self.lead > 0 then self.lead = {} end
    self:emit(pcm, send)
    self.level, self.sentAt = level, clock.now()
    return count
end

-- A manual press sends only the live input, never earlier automatic pre-roll.
function Input:read(mic, pressed, send)
    if pressed then
        self.remaining = 0
        if #self.lead > 0 then self.lead = {} end
    end
    local sent = 0
    for _ = 1, 5 do
        local pcm = mic:read()
        if not pcm then return end
        local level = opus.level(pcm)
        if pressed or self:audible(level) then
            sent = sent + self:send(pcm, level, send)
            if sent >= burstLimit then return end
        else
            self:buffer(pcm)
        end
    end
    mic:clear()
end

return Input
