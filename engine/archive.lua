local Codec = require("engine.archive.codec")
local Journal = require("engine.archive.journal")
local Archive = {}
Archive.__index = Archive

-- Unmanaged test games use a private in-memory store scoped to this simulation.
function Archive.new(sim, domain)
    assert(Journal.name(domain, "test"))
    local store = sim.profiles and sim.profiles.store
    if not store or not store.readRecord then
        local owner = store or sim
        owner.worldRecords = owner.worldRecords or require("engine.profiles").temporary(0)
        store = owner.worldRecords
    end
    return setmetatable({domain = domain, sim = sim, store = store}, Archive)
end

function Archive:get(key)
    local id = Journal.name(self.domain, key)
    if not id then return nil, "invalid record key" end
    local bytes, err = self.store:readRecord(id)
    if not bytes then return nil, err end
    return Codec.decode(bytes, Journal.recordLimit)
end

-- Save game data and the exact balances/inventories that paid for it together.
function Archive:write(records, players)
    if type(records) ~= "table" or not next(records) then return false end
    local changes, size = {}, 0
    for key, value in pairs(records) do
        local id = Journal.name(self.domain, key)
        local data = id and Codec.encode(value, Journal.recordLimit)
        if not data then return false end
        size = size + #data
        if size > Journal.limit then return false end
        changes[id] = data
    end
    local sessions = self.sim.profiles
    if sessions and players then
        for _, player in ipairs(players) do
            local name = player.name
            if self.sim.players[player.id] ~= player or changes[name] or not sessions.saved[name] then return false end
            changes[name] = sessions.codec.encode(player)
            if not changes[name] then return false end
        end
    end
    if not self.store:writeGroup(changes) then return false end
    if sessions and players then
        for _, player in ipairs(players) do sessions.saved[player.name] = changes[player.name] end
    end
    return true
end

return Archive
