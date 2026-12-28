-- Simulate ordered, unreliable movement messages. Later datagrams supersede late arrivals on this channel.
local Wire = {}
Wire.__index = Wire

function Wire.new(offset, loss)
    return setmetatable({offset = offset, loss = loss, queue = {}, latest = 0, sent = 0, bytes = 0, peak = 0}, Wire)
end

-- Index the jitter by send time, independently of the number of messages emitted by the codec.
local function random(index)
    return math.sin(index * 127.1 + 31.7) * 43758.5453 % 1
end

function Wire:send(frame, data)
    if frame ~= self.last then self.last, self.part = frame, 0 end
    self.part = self.part + 1
    self.sent, self.bytes = self.sent + 1, self.bytes + #data
    self.peak = math.max(self.peak, #data)
    assert(#data <= 1200)
    local key = self.offset + frame * 37
    if random(key + self.part) < self.loss then return end
    local delay = 2 + math.floor(random(key) * 2)
    if random(key - 2) < 0.04 then delay = delay + 3 end
    local due = frame + delay
    local packets = self.queue[due] or {}
    self.queue[due] = packets
    packets[#packets + 1] = {seq = self.sent, data = data}
end

function Wire:receive(frame, visit)
    for _, packet in ipairs(self.queue[frame] or {}) do
        if packet.seq > self.latest then
            self.latest = packet.seq
            visit(packet.data)
        end
    end
    self.queue[frame] = nil
end

return Wire
