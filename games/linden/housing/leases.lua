local Homes = require("games.linden.housing.homes")
local Furniture = require("games.linden.housing.furniture")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Text = require("games.linden.social.text")
local Leases = {}
Leases.__index = Leases

local function number(n)
    return type(n) == "number" and n % 1 == 0 and n >= 0 and n < 1e12
end

local function person(id)
    return type(id) == "string" and id ~= ""
end

-- Fail the entire read on a damaged contract. In particular, never turn a broken tenant into a vacancy.
local function valid(flat, lease)
    if not flat or type(lease) ~= "table" or not number(lease.revision)
        or type(lease.keys) ~= "table" or type(lease.items) ~= "table" then return false end
    if lease.tenant == nil then
        return lease.expires == nil and lease.paid == nil and not next(lease.keys) and not next(lease.items)
    end
    if not person(lease.tenant) then return false end
    if lease.paid ~= nil then
        if not Money.valid(lease.paid) or lease.paid == 0 or lease.expires ~= nil then return false end
    elseif not number(lease.expires) or lease.expires == 0 then
        return false
    end
    local seen, count = {}, 0
    for who, key in pairs(lease.keys) do
        count = count+1
        if not person(who) or who == lease.tenant or count > Homes.keyLimit or type(key) ~= "table"
            or not number(key.ticket) or key.ticket == 0 or key.ticket > lease.revision or seen[key.ticket]
            or type(key.name) ~= "string" or #key.name > 64 or not Text.valid(key.name) then return false end
        seen[key.ticket] = true
    end
    for index, piece in pairs(lease.items) do
        if not flat.slots[index] or not Furniture.byId[piece] then return false end
    end
    return true
end

local function copy(t)
    local result = {}
    for key, value in pairs(t) do result[key] = value end
    return result
end

function Leases.vacant(revision)
    return {revision = revision, keys = {}, items = {}}
end

function Leases.draft(lease)
    return {
        tenant = lease.tenant, expires = lease.expires, paid = lease.paid, revision = lease.revision+1,
        keys = copy(lease.keys), items = copy(lease.items),
    }
end

function Leases.new(sim)
    local archive = require("engine.archive").new(sim, "housing")
    local records, err = archive:get("homes")
    if err or records ~= nil and type(records) ~= "table" then return end
    records = records or {}
    local tenants = {}
    for id, lease in pairs(records) do
        if not valid(Homes.byId[id], lease) or tenants[lease.tenant] then return end
        if lease.tenant then tenants[lease.tenant] = true end
    end
    for _, flat in ipairs(Homes) do records[flat.id] = records[flat.id] or Leases.vacant(0) end
    return setmetatable({archive = archive, records = records}, Leases)
end

-- Publish the staged contract only after its bank change and profile revision have committed together.
function Leases:save(flat, draft, player, delta)
    local records = copy(self.records)
    records[flat.id] = draft
    local e, bank, revision
    if delta then
        e = player.economy
        if e.bank + delta < 0 then return "funds" end
        if not Money.valid(e.bank + delta) then return "ceiling" end
        bank, revision = e.bank, e.revision
        e.bank, e.revision = bank+delta, Record.next(e)
    end
    if not self.archive:write({homes = records}, delta and {player}) then
        if e then e.bank, e.revision = bank, revision end
        return "error"
    end
    self.records = records
end

return Leases
