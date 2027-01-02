-- Who rents what from the city, until when, and who else has a key. People are named by their figure, flats, garages and
-- containers by their id. `units` holds the running contract of each. Without one it belongs to the city. A free flat and
-- a free garage stay open to everybody. `tenants` lists the contracts of a figure by the same ids, also those that ran
-- out, until their tenant has heard of it. `limit` is how many contracts a figure may have, `most` how many keys one has.
local Roster = require("games.linden.jobs.roster")
local Units = require("games.linden.tenancy.units")
local Leases = {term = 30*24*60*60, most = 8, limit = 6}
Leases.__index = Leases

function Leases.new()
    return setmetatable({units = {}, tenants = {}}, Leases)
end

local function write(self, ...)
    if self.database then self.database:write(...) end
end

-- `guests` holds the visitors somebody has let in. They only count for this session.
local function contract(self, tenant, unit, ends, locked)
    local lease = {tenant = tenant, unit = unit, ends = ends, locked = locked, keys = {}, guests = {}}
    self.tenants[tenant] = self.tenants[tenant] or {}
    self.tenants[tenant][unit], self.units[unit] = lease, lease
    return lease
end

-- A flat that an update took away keeps its row. The youngest contract of a flat is the last one to claim it.
function Leases:load(database)
    self.database = database
    for _, row in ipairs(database:read("SELECT tenant, unit, ends, locked FROM rentals ORDER BY ends")) do
        if Units.get(row[2]) then contract(self, row[1], row[2], tonumber(row[3]), row[4] == "t") end
    end
    for _, row in ipairs(database:read("SELECT tenant, unit, figure FROM rental_keys")) do
        local lease = self.tenants[row[1]] and self.tenants[row[1]][row[2]]
        if lease then lease.keys[row[3]] = true end
    end
end

-- Nobody pays for a contract that a restart would forget.
function Leases:offline()
    return self.database ~= nil and self.database.failed == true
end

-- The running contract of a figure for a unit.
function Leases:of(figure, unit)
    local lease = self.units[unit]
    return lease and lease.tenant == figure and lease or nil
end

-- The contracts of a figure, those that run and those that ran out.
function Leases:all(figure)
    local running, over = {}, {}
    for unit, lease in pairs(self.tenants[figure] or {}) do
        local list = self.units[unit] == lease and running or over
        list[#list + 1] = lease
    end
    return running, over
end

-- The keys of an earlier contract never fit again, not even if the same figure comes back to the same flat.
function Leases:sign(figure, unit, now)
    local lease = contract(self, figure, unit.id, now + Leases.term, true)
    write(self, "DELETE FROM rentals WHERE tenant = $1 AND unit = $2", figure, unit.id)
    write(self, "INSERT INTO rentals (tenant, unit, ends) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING", figure, unit.id, lease.ends)
    return lease
end

-- The paid time follows after the time that is left.
function Leases:extend(lease)
    lease.ends = lease.ends + Leases.term
    write(self, "UPDATE rentals SET ends = $3 WHERE tenant = $1 AND unit = $2", lease.tenant, lease.unit, lease.ends)
end

function Leases:lock(lease, locked)
    lease.locked = locked
    write(self, "UPDATE rentals SET locked = $3 WHERE tenant = $1 AND unit = $2", lease.tenant, lease.unit, locked and "t" or "f")
end

function Leases:grant(lease, figure)
    lease.keys[figure] = true
    write(self, "INSERT INTO rental_keys (tenant, unit, figure) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING",
        lease.tenant, lease.unit, figure)
end

function Leases:revoke(lease, figure)
    lease.keys[figure] = nil
    write(self, "DELETE FROM rental_keys WHERE tenant = $1 AND unit = $2 AND figure = $3", lease.tenant, lease.unit, figure)
end

-- The flat is free again and no key fits any more.
function Leases:finish(lease)
    self.units[lease.unit], lease.keys, lease.guests = nil, {}, {}
    write(self, "DELETE FROM rental_keys WHERE tenant = $1 AND unit = $2", lease.tenant, lease.unit)
end

-- Nobody has to hear of this contract any more.
function Leases:forget(lease)
    local own = self.tenants[lease.tenant]
    own[lease.unit] = nil
    if not next(own) then self.tenants[lease.tenant] = nil end
    write(self, "DELETE FROM rentals WHERE tenant = $1 AND unit = $2", lease.tenant, lease.unit)
end

-- The running contracts whose time is up.
function Leases:due(now)
    local list = {}
    for _, lease in pairs(self.units) do if lease.ends <= now then list[#list + 1] = lease end end
    return list
end

-- A new figure of the same account keeps its contracts with the keys it gave away. Borrowed keys stay behind.
function Leases:inherit(from, to)
    local own = self.tenants[from]
    if own then
        self.tenants[from], self.tenants[to] = nil, own
        for _, lease in pairs(own) do lease.tenant = to end
        write(self, "UPDATE rentals SET tenant = $2 WHERE tenant = $1", from, to)
    end
    self:surrender(from)
end

-- A figure loses every key it has borrowed.
function Leases:surrender(figure)
    for _, lease in pairs(self.units) do if lease.keys[figure] then self:revoke(lease, figure) end end
end

-- The account behind a figure.
function Leases.account(figure)
    return figure:match("^[^:]+")
end

-- Whether a figure has a key of its own.
function Leases.holds(lease, figure)
    return lease.tenant == figure or lease.keys[figure] == true
end

-- Whether somebody may open the locked flat from outside.
function Leases.opens(lease, player)
    return Leases.holds(lease, Roster.figure(player)) or lease.guests[player] == true
end

return Leases
