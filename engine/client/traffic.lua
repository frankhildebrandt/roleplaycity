local Traffic = {}
Traffic.__index = Traffic
local interval, window, wrap = 0.25, 1, 2^32

-- One meter belongs to one connection, so a new session starts without old readings.
function Traffic.new(host)
    return setmetatable({host = host, snapshots = 0, samples = {}}, Traffic)
end

-- Average change per second across the kept samples. The transport counters start over after 32 bits.
local function rates(samples)
    local first, last, result = samples[1], samples[#samples], {}
    for name, value in pairs(last.counters) do
        result[name] = (value - first.counters[name]) % wrap / (last.time - first.time)
    end
    return result
end

-- Read the local counters four times per second and average the last second. This sends nothing.
-- A client from before the transport counters only measures the snapshots.
function Traffic:update(now)
    local samples = self.samples
    local last = samples[#samples]
    if last and now - last.time < interval then return end
    local counters = {snapshots = self.snapshots}
    if self.host.traffic then
        counters.up, counters.packetsUp, counters.down, counters.packetsDown, self.ping, self.jitter = self.host:traffic(1)
    end
    samples[#samples + 1] = {time = now, counters = counters}
    while samples[3] and now - samples[2].time >= window do table.remove(samples, 1) end
    if last then self.rates = rates(samples) end
end

return Traffic
