-- Who rents which flat of the city, until when, and who else has a key. People are named by their figure, flats by their
-- id. `units` holds the running contract of a flat. Without one it belongs to the city and stays open to everybody.
-- `tenants` also keeps a contract that ran out, until its tenant has heard of it.
local Roster = require("games.linden.jobs.roster")
local Stock = require("games.linden.klint.homes.stock")
local Leases = {term = 30*24*60*60, most = 8}
Leases.__index = Leases

function Leases.new()
    return setmetatable({units = {}, tenants = {}}, Leases)
end

local function write(self, ...)
    if self.database then self.database:write(...) end
end

-- `guests` holds the visitors somebody has let in. They only count for this session.
local function contract(tenant, unit, ends, locked)
    return {tenant = tenant, unit = unit, ends = ends, locked = locked, keys = {}, guests = {}}
end

-- A flat that an update took away keeps its row. The youngest contract of a flat is the last one to claim it.
function Leases:load(database)
    self.database = database
    Stock.all()
    for _, row in ipairs(database:read("SELECT tenant, unit, ends, locked FROM homes ORDER BY ends")) do
        local tenant, unit = row[1], row[2]
        if Stock.units[unit] then
            local lease = contract(tenant, unit, tonumber(row[3]), row[4] == "t")
            self.tenants[tenant], self.units[unit] = lease, lease
        end
    end
    for _, row in ipairs(database:read("SELECT tenant, figure FROM home_keys")) do
        local lease = self.tenants[row[1]]
        if lease then lease.keys[row[2]] = true end
    end
end

-- Nobody pays for a contract that a restart would forget.
function Leases:offline()
    return self.database ~= nil and self.database.failed == true
end

-- The running contract of a figure.
function Leases:of(figure)
    local lease = self.tenants[figure]
    return lease and self.units[lease.unit] == lease and lease or nil
end

-- The keys of an earlier flat never fit the new one, not even if an update took that flat away.
function Leases:sign(figure, unit, now)
    local lease = contract(figure, unit.id, now + Leases.term, true)
    self.tenants[figure], self.units[unit.id] = lease, lease
    write(self, [[INSERT INTO homes (tenant, unit, ends) VALUES ($1, $2, $3) ON CONFLICT (tenant) DO UPDATE
        SET unit = excluded.unit, ends = excluded.ends, locked = true, signed_at = now()]], figure, unit.id, lease.ends)
    write(self, "DELETE FROM home_keys WHERE tenant = $1", figure)
    return lease
end

-- The paid time follows after the time that is left.
function Leases:extend(lease)
    lease.ends = lease.ends + Leases.term
    write(self, "UPDATE homes SET ends = $2 WHERE tenant = $1", lease.tenant, lease.ends)
end

function Leases:lock(lease, locked)
    lease.locked = locked
    write(self, "UPDATE homes SET locked = $2 WHERE tenant = $1", lease.tenant, locked and "t" or "f")
end

function Leases:grant(lease, figure)
    lease.keys[figure] = true
    write(self, "INSERT INTO home_keys (tenant, figure) VALUES ($1, $2) ON CONFLICT DO NOTHING", lease.tenant, figure)
end

function Leases:revoke(lease, figure)
    lease.keys[figure] = nil
    write(self, "DELETE FROM home_keys WHERE tenant = $1 AND figure = $2", lease.tenant, figure)
end

-- The flat is free again and no key fits any more.
function Leases:finish(lease)
    self.units[lease.unit], lease.keys, lease.guests = nil, {}, {}
    write(self, "DELETE FROM home_keys WHERE tenant = $1", lease.tenant)
end

-- Nobody has to hear of this contract any more.
function Leases:forget(lease)
    self.tenants[lease.tenant] = nil
    write(self, "DELETE FROM homes WHERE tenant = $1", lease.tenant)
end

-- The running contracts whose time is up.
function Leases:due(now)
    local list = {}
    for _, lease in pairs(self.units) do if lease.ends <= now then list[#list + 1] = lease end end
    return list
end

-- A new figure of the same account keeps its flat with the keys it gave away. Borrowed keys stay behind.
function Leases:inherit(from, to)
    local own = self.tenants[from]
    if own then
        self.tenants[from], self.tenants[to], own.tenant = nil, own, to
        write(self, "UPDATE homes SET tenant = $2 WHERE tenant = $1", from, to)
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
