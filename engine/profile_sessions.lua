local Sessions = {}
Sessions.__index = Sessions

function Sessions.new(game, store, dt)
    if not store or not game.profile then return end
    local interval = math.max(1, math.floor(10 / (dt * game.capacity)))
    return setmetatable({
        store = store, codec = game.profile, interval = interval, saved = {}, pending = {},
    }, Sessions)
end

-- A failed write must remain dirty. Never put a name, path or record in the log.
function Sessions:save(player)
    local name, data = player.name, self.codec.encode(player)
    if data and (self.saved[name] == data or self.store:write(name, data)) then
        self.saved[name] = data
        return true
    end
    io.stderr:write("Could not save character profile\n")
    return false, data
end

-- Neither cache entry can advance without the other, even when both players disconnect immediately.
function Sessions:savePair(a, b)
    if a.name == b.name or not self.saved[a.name] or not self.saved[b.name] or not self.store.writePair then
        return false
    end
    local first, second = self.codec.encode(a), self.codec.encode(b)
    if not first or not second or not self.store:writePair(a.name, first, b.name, second) then return false end
    self.saved[a.name], self.saved[b.name] = first, second
    return true
end

-- Something moved between a character and the world. Both sides reach the disk together or not at all.
function Sessions:saveWith(player, name, data)
    local record = self.codec.encode(player)
    if not record or not self.saved[player.name] or not self.store.writePair
        or not self.store:writePair(player.name, record, name, data) then return false end
    self.saved[player.name] = record
    return true
end

-- The first save turns an older record into the current format. A server of that version can only read the copy.
local function secured(self, name, data)
    local label = data and self.codec.former and self.codec.former(data)
    return not label or not self.store.keep or self.store:keep(name, label, data)
end

-- Reserve one session per exact pseudonym, including on an explicitly enabled local server.
function Sessions:join(sim, player)
    local name = player.name
    if self.saved[name] then return false end
    local data, err = self.pending[name]
    if not data then data, err = self.store:read(name) end
    if err or (data and not self.codec.restore(sim.world, player, sim.players, data, sim.game.radius))
        or (self.codec.attach and not self.codec.attach(player, self.store)) or not secured(self, name, data) then
        io.stderr:write("Could not load character profile\n")
        return false
    end
    if data then player.restored = true end
    if not self.pending[name] then self.saved[name] = data end
    if not self:save(player) then
        self.saved[name] = nil
        return false
    end
    self.pending[name] = nil
    return true
end

-- Retain just the serialized character if the disk is unavailable during disconnect.
function Sessions:leave(player)
    local _, unsaved = self:save(player)
    self.pending[player.name], self.saved[player.name] = unsaved, nil
end

function Sessions:retry(name)
    if not self.store:write(name, self.pending[name]) then return false end
    self.pending[name] = nil
    return true
end

-- Spread checkpoints across network slots, including when a whole crowd joined at once.
function Sessions:step(sim)
    if self.store.recover and sim.tick % 60 == 0 then self.store:recover() end
    if sim.tick % self.interval == 0 then
        local slot = (sim.tick / self.interval - 1) % sim.game.capacity + 1
        local player = sim.players[slot]
        if player then self:save(player) end
    elseif sim.tick % 60 == 1 then
        local name = self.nextRetry
        if not self.pending[name] then name = next(self.pending) end
        if name then
            self.nextRetry = next(self.pending, name)
            self:retry(name)
        end
    end
end

function Sessions:flush(players)
    local ok = not self.store.recover or self.store:recover()
    for _, player in pairs(players) do
        if not self:save(player) then ok = false end
    end
    for name in pairs(self.pending) do
        if not self:retry(name) then ok = false end
    end
    return ok
end

return Sessions
