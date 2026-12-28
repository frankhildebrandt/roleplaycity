-- Unreliable movements supersede late arrivals. Reliable messages keep their order through retries.
local Wire = {}
Wire.__index = Wire

function Wire.new(offset, loss)
    return setmetatable({offset = offset, loss = loss, queue = {}, latest = 0, sent = 0, bytes = 0, peak = 0}, Wire)
end

-- Index the jitter by send time, independently of the number of messages emitted by the codec.
local function random(index)
    return math.sin(index * 127.1 + 31.7) * 43758.5453 % 1
end

function Wire:send(frame, data, reliable)
    if frame ~= self.last then self.last, self.part = frame, 0 end
    self.part = self.part + 1
    self.sent, self.bytes = self.sent + 1, self.bytes + #data
    self.peak = math.max(self.peak, #data)
    assert(#data <= 1200)
    local key = self.offset + frame * 37
    -- Model a retry of just the missing reliable part after 100 ms. Include its traffic.
    while random(key + self.part) < self.loss do
        if not reliable then return end
        assert(self.loss < 1)
        frame, key = frame + 6, key + 6 * 37
        self.sent, self.bytes = self.sent + 1, self.bytes + #data
    end
    local delay = 2 + math.floor(random(key) * 2)
    if random(key - 2) < 0.04 then delay = delay + 3 end
    local due = frame + delay
    if reliable then
        due = math.max(due, self.ordered or 0)
        self.ordered = due
    end
    local packets = self.queue[due] or {}
    self.queue[due] = packets
    packets[#packets + 1] = {seq = self.sent, data = data, reliable = reliable}
end

function Wire:receive(frame, visit)
    for _, packet in ipairs(self.queue[frame] or {}) do
        if packet.reliable or packet.seq > self.latest then
            if not packet.reliable then self.latest = packet.seq end
            visit(packet.data, packet.reliable)
        end
    end
    self.queue[frame] = nil
end

return Wire
