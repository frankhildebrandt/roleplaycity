local book = require("games.linden.economy.booking")
local Codec = require("games.linden.economy.codec")
local Keys = require("games.linden.economy.keys")
local Leases = require("games.linden.klint.homes.leases")
local Parcels = require("games.linden.errands.parcels")
local Roster = require("games.linden.jobs.roster")
local Units = require("games.linden.tenancy.units")
local Cupboard = require("games.linden.tenancy.cupboard")
-- What the tenants store. Each cupboard of a flat, a garage or a container is a store of its own and named by both. All
-- stores of an account share a file, so the next tenant finds empty cupboards, and nothing has to move when a contract
-- ends: whatever stands in no rented place any more waits at the City Hall. A file is read once somebody needs it. A
-- damaged one stays closed, is never overwritten and is tried again after "patience" seconds.
local Cupboards = {patience = 60}
Cupboards.__index = Cupboards
local header = "cupboards 1\n"

-- "void" tells which parcels have lost their order.
function Cupboards.new(sessions, leases, objects, void)
    return setmetatable({sessions = sessions, leases = leases, objects = objects, void = void, accounts = {}, unreadable = {}, news = {}},
        Cupboards)
end

local function store(name, unit, place, bag)
    return {name = name, unit = unit, place = place, revision = 1, bag = bag or {id = "cupboard", key = Keys.next(), slots = {}}}
end

local function decode(name, data)
    if data:sub(1, #header) ~= header then return end
    local stores = {}
    for line in data:sub(#header + 1):gmatch("[^\n]*\n") do
        local unit, place, code = line:match("^(%S+) (%S+) (%S+)\n$")
        local bag = code and Codec.decode(code)
        if not bag or bag.id ~= "cupboard" or stores[unit .. " " .. place] then return end
        stores[unit .. " " .. place] = store(name, unit, place, bag)
    end
    return data:sub(-1) == "\n" and stores or nil
end

-- One line for each store with something in it. "bag" stands for the new content of "entry".
local function encode(stores, entry, bag)
    local lines = {}
    for id, other in pairs(stores) do
        local content = other == entry and bag or other.bag
        if next(content.slots) then lines[#lines + 1] = id .. " " .. Codec.encode(content) .. "\n" end
    end
    table.sort(lines)
    return header .. table.concat(lines)
end

local function load(self, name)
    local data, err
    if self.sessions then data, err = self.sessions.store:read("&" .. name) end
    local stores = not err and (not data and {} or decode(name, data))
    if stores then return stores end
    if not self.unreadable[name] then io.stderr:write("Could not load the cupboards of a tenant\n") end
    self.unreadable[name], self.news[name] = clock.now() + Cupboards.patience, true
end

-- The stores of an account, or nothing while its file is unreadable.
local function stores(self, name)
    if not self.accounts[name] and clock.now() >= (self.unreadable[name] or 0) then self.accounts[name] = load(self, name) end
    return self.accounts[name]
end

-- Parcels without an order disappear.
local function swept(self, entry)
    if self.void and Parcels.take(entry.bag, self.void) > 0 then
        entry.revision, self.news[entry.name] = entry.revision + 1, true
    end
    return entry
end

-- One store of an account, or nothing while its file is unreadable.
function Cupboards:of(name, unit, place)
    local own = stores(self, name)
    if not own then return end
    local id = unit .. " " .. place
    own[id] = own[id] or store(name, unit, place)
    return swept(self, own[id])
end

-- Put the things of a dead figure aside under a label. The next one of the account starts with empty cupboards.
function Cupboards:archive(name, label)
    self.accounts[name], self.unreadable[name], self.news[name] = nil, nil, true
    if self.sessions then self.sessions.store:archive("&" .. name, label) end
end

-- Whether a store stands where its account still has a contract.
local function placed(self, entry)
    local lease, unit = self.leases.units[entry.unit], Units.get(entry.unit)
    return lease ~= nil and Leases.account(lease.tenant) == entry.name and Cupboard.has(self.objects, unit, entry.place)
end

-- The stores of an account that wait at the City Hall, in a fixed order.
function Cupboards:waiting(name)
    local list = {}
    for _, entry in pairs(stores(self, name) or {}) do
        if next(entry.bag.slots) and next(swept(self, entry).bag.slots) and not placed(self, entry) then list[#list + 1] = entry end
    end
    table.sort(list, function(a, b) return a.unit .. " " .. a.place < b.unit .. " " .. b.place end)
    return list
end

-- Whether the list of what waits for an account may have changed without its doing, once for each change. A damaged file
-- becomes news as soon as it can be read.
function Cupboards:changed(name)
    if not self.news[name] or not stores(self, name) then return false end
    self.news[name] = nil
    return true
end

-- The stores in front of somebody. Everybody with a key opens them, a visitor does not. At the counter of the City Hall
-- the owner collects what waits there.
local function within(self, world, player)
    if Cupboard.collects(player) then return self:waiting(player.name) end
    local unit, place = Cupboard.near(world, player)
    local lease = unit and self.leases.units[unit.id]
    local list = {}
    if not lease or not Leases.holds(lease, Roster.figure(player)) then return list end
    for i, part in ipairs(Cupboard.parts(unit, place)) do
        list[i] = self:of(Leases.account(lease.tenant), unit.id, part)
    end
    return list
end

-- The store in front of somebody with this name. "cupboard-2" stands for the second one, whatever its name is.
function Cupboards:reach(world, player, key)
    local list = within(self, world, player)
    local number = key:match("^cupboard%-(%d)$")
    if number then return list[tonumber(number)] end
    for _, entry in ipairs(list) do if entry.bag.key == key then return entry end end
end

-- How many things of each kind lie in a container and in the bags inside it.
local function tally(bag, counts)
    for _, thing in pairs(bag.slots) do
        counts[thing.id] = (counts[thing.id] or 0) + (thing.count or 1)
        if thing.slots then tally(thing, counts) end
    end
    return counts
end

local function gains(before, after)
    local had = tally(before, {})
    for id, count in pairs(tally(after, {})) do if count > (had[id] or 0) then return true end end
    return false
end

-- Save the person and the stores of the account as one. Only after that the new state counts. The City Hall only hands
-- things out.
function Cupboards:book(player, draft, entry, bag)
    if Cupboard.collects(player) and gains(entry.bag, bag) then return "counter" end
    draft.ground = nil
    local booked = book({[player] = draft}, function()
        return not self.sessions
            or self.sessions:saveWith(player, "&" .. entry.name, encode(self.accounts[entry.name], entry, bag))
    end)
    if not booked then return "error" end
    entry.bag, entry.revision = bag, entry.revision + 1
end

return Cupboards
