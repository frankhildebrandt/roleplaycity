local Sessions = {}
Sessions.__index = Sessions

function Sessions.new(game, store, dt)
    if not store or not game.profile then return end
    -- A game may look after everything that is written.
    store = game.ledger and game.ledger(store) or store
    local interval = math.max(1, math.floor(10 / (dt * game.capacity)))
    return setmetatable({
        store = store, codec = game.profile, interval = interval, saved = {}, pending = {},
    }, Sessions)
end

-- Name the kind of fault for the operator. Never put a name, path or record in the log.
local function report(text, reason)
    io.stderr:write(("%s: %s\n"):format(text, reason))
end

-- The record of a player. The codec falls back on parts of the last one, so a fault in one field loses nothing else.
-- Nothing is written any more for somebody who leaves after a Lua error, see Simulation:expel.
function Sessions:record(player)
    if player.discarded then return end
    local data, reason = self.codec.encode(player, self.saved[player.name])
    if reason then
        report(data and "Kept a part of the last character profile" or "Could not save character profile", reason)
    end
    return data
end

-- A failed write must remain dirty. A guest role has no record, so nothing that has to last can succeed for it.
function Sessions:save(player)
    if player.guest then return false end
    local name, data = player.name, self:record(player)
    if not data then return false end
    if self.saved[name] == data or self.store:write(name, data) then
        self.saved[name] = data
        return true
    end
    report("Could not save character profile", "storage")
    return false, data
end

-- Neither cache entry can advance without the other, even when both players disconnect immediately.
function Sessions:savePair(a, b)
    if a.name == b.name or not self.saved[a.name] or not self.saved[b.name] or not self.store.writePair then
        return false
    end
    local first, second = self:record(a), self:record(b)
    if not first or not second then return false end
    if not self.store:writePair(a.name, first, b.name, second) then
        report("Could not save two character profiles", "storage")
        return false
    end
    self.saved[a.name], self.saved[b.name] = first, second
    return true
end

-- Something moved between a character and the world. Both sides reach the disk together or not at all.
function Sessions:saveWith(player, name, data)
    return self:saveAll(player, {{name, data}})
end

local function together(store, records)
    local a, b, c = unpack(records)
    if c then return store.writeAll and store:writeAll(records) end
    return store.writePair and store:writePair(a[1], a[2], b[1], b[2])
end

-- The same with several records of the world, each as {name, data}.
function Sessions:saveAll(player, records)
    if not self.saved[player.name] then return false end
    local record = self:record(player)
    if not record then return false end
    if not together(self.store, {{player.name, record}, unpack(records)}) then
        report("Could not save character profile and bags", "storage")
        return false
    end
    self.saved[player.name] = record
    return true
end

-- The first save turns an older record into the current format. A server of that version can only read the copy.
local function secured(self, name, data)
    local label = data and self.codec.former and self.codec.former(data)
    return not label or not self.store.keep or self.store:keep(name, label, data)
end

-- Put the record of a figure aside before another one takes its place.
function Sessions:secure(player)
    return secured(self, player.name, self.saved[player.name])
end

-- Run `act` as if a figure had already left the world. It gets everybody else.
local function without(sim, figure, act)
    local others, crowd = {}, figure and sim.world.occupants
    for id, other in pairs(sim.present) do
        if other ~= figure then others[id] = other end
    end
    if crowd then crowd:remove(figure) end
    local done = act(others)
    if crowd then crowd:update(figure) end
    return done
end

-- Reserve one session per exact pseudonym, including on an explicitly enabled local server. `previous` is the figure this
-- one follows on the same connection.
function Sessions:join(sim, player, previous)
    local name = player.name
    if self.saved[name] then return false end
    local data, err = self.pending[name]
    if not data then data, err = self.store:read(name) end
    local function restore(others) return self.codec.restore(sim.world, player, others, data, sim.game.radius) end
    if err or (data and not without(sim, previous, restore))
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

-- Bring back the saved figure of somebody who has been playing a guest. The guest itself is not in its way.
function Sessions:recall(sim, guest)
    local own = guest.guest.name
    local fresh = sim.game.spawn(guest.id, own)
    local restored = without(sim, guest, function(others)
        return self.codec.restore(sim.world, fresh, others, self.saved[own], sim.game.radius)
    end)
    if not restored or self.codec.attach and not self.codec.attach(fresh, self.store) then return end
    fresh.restored, fresh.recalled = true, guest.guest
    return fresh
end

-- Retain just the serialized character if the disk is unavailable during disconnect.
function Sessions:leave(player)
    if player.guest then return self:release(player.guest.name) end
    local _, unsaved = self:save(player)
    self.pending[player.name], self.saved[player.name] = unsaved, nil
end

-- A join that ended in a Lua error must not keep the name taken.
function Sessions:release(name)
    self.saved[name] = nil
end

function Sessions:retry(name)
    if not self.store:write(name, self.pending[name]) then return false end
    self.pending[name] = nil
    return true
end

-- Somebody who cannot even be encoded must not cost the others their last state.
local function attempt(self, player)
    local ok, saved = pcall(self.save, self, player)
    if not ok then report("Could not save character profile", "error") end
    return ok and saved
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
        if not player.guest and not attempt(self, player) then ok = false end
    end
    for name in pairs(self.pending) do
        if not self:retry(name) then ok = false end
    end
    return ok
end

return Sessions
