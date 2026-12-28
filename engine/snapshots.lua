local Protocol = require("engine.protocol")
local Delta = require("engine.delta")
local Snapshots = {}
Snapshots.__index = Snapshots

-- Up to 24 bytes of metadata leave each part below the 1200-byte budget.
local payload, maxBytes = 1152, 64 * 1024

function Snapshots.new()
    return setmetatable({history = {}, ticks = {}, confirmed = -1}, Snapshots)
end

-- Equal history limits keep each usable reference available at the receiver despite loss.
local function remember(self, view)
    if #self.ticks == 16 then self.history[table.remove(self.ticks, 1)] = nil end
    self.ticks[#self.ticks + 1] = view.tick
    self.history[view.tick] = view
end

-- Ignore stale acknowledgements and ticks never sent to this connection.
function Snapshots:ack(sequence)
    local latest = self.ticks[#self.ticks]
    if not latest then return end
    local tick = latest - (latest - sequence) % 65536
    if tick > self.confirmed and self.history[tick] then
        self.confirmed, self.retryAt = tick, nil
    end
end

-- Let ENet retry individual parts of a large initial view instead of resending the full roster every tick.
-- If no confirmation arrives within a second, start from a fresh view.
function Snapshots:encode(sim, player, rows, emit)
    if self.retryAt and sim.tick < self.retryAt then return end
    local base = self.history[self.confirmed]
    local data, view, same = Protocol.snapshot(sim, player, rows, base)
    if same and self.nextIdle and sim.tick < self.nextIdle then return end
    self.nextIdle = same and sim.tick + 6 or nil
    remember(self, view)
    if #data <= payload then return emit(data, false) end
    if not base then self.retryAt = sim.tick + 60 end
    assert(#data <= maxBytes, "Snapshot exceeds reassembly limit")
    for i = 1, math.ceil(#data / payload) do
        local header = ("F %d %d %d\n"):format(sim.tick, i, #data)
        emit(header .. data:sub((i - 1) * payload + 1, i * payload), not base)
    end
end

-- Buffer at most one tick. The declared size also fixes the length of the last part.
local function collect(self, data, tick)
    local index, size, start = data:match("^F %d+ (%d+) (%d+)\n()")
    if not index or #index > 2 or #size > 5 then return end
    index, size = tonumber(index), tonumber(size)
    if size <= payload or size > maxBytes or index < 1 or index > math.ceil(size / payload) then return end
    if #data - start + 1 ~= math.min(payload, size - (index - 1) * payload) then return end
    local parts = self.partial
    if not parts or tick > parts.tick then
        parts = {tick = tick, size = size, missing = math.ceil(size / payload)}
        self.partial = parts
    end
    if size ~= parts.size or parts[index] then return end
    parts[index] = data:sub(start)
    parts.missing = parts.missing - 1
    if parts.missing == 0 then
        self.partial = nil
        return table.concat(parts)
    end
end

-- Commit players, doors and count together, only after receiving every part.
function Snapshots:decode(data, game, id, applied)
    local kind, tick = data:match("^([SBF]) (%d+) ")
    if kind then
        if #tick > 12 then return end
        tick = tonumber(tick)
    elseif data:sub(1, 1) == "M" then
        tick = Delta.tick(data)
    end
    if not tick then return end
    if tick <= applied or (self.partial and tick < self.partial.tick) then return end
    if kind == "F" then
        data = collect(self, data, tick)
        if not data then return end
    elseif #data > payload then
        return
    end
    local view = Protocol.readSnapshot(data, game, self.history)
    if not view or view.tick ~= tick or not view.players[id] then return end
    self.partial = nil
    remember(self, view)
    return view
end

return Snapshots
