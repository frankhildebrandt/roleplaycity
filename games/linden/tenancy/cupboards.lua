local book = require("games.linden.economy.booking")
local Codec = require("games.linden.economy.codec")
local Keys = require("games.linden.economy.keys")
local Leases = require("games.linden.klint.homes.leases")
local Parcels = require("games.linden.errands.parcels")
local Roster = require("games.linden.jobs.roster")
local Cupboard = require("games.linden.tenancy.cupboard")
-- What the tenants keep at home. The things belong to an account and not to a flat, so they move along and nothing is
-- lost when a contract ends. Each cupboard is a file of its own and is read once somebody opens it. A damaged one stays
-- closed, is never overwritten and is tried again after "patience" seconds.
local Cupboards = {patience = 60}
Cupboards.__index = Cupboards
local header = "cupboard 1\n"

-- "void" tells which parcels have lost their order.
function Cupboards.new(sessions, leases, void)
    return setmetatable({sessions = sessions, leases = leases, void = void, entries = {}, unreadable = {}}, Cupboards)
end

local function empty()
    return {id = "cupboard", key = Keys.next(), slots = {}}
end

local function decode(data)
    local bag = data:sub(1, #header) == header and Codec.decode(data:sub(#header + 1))
    return bag and bag.id == "cupboard" and bag
end

local function load(self, name)
    local data, err
    if self.sessions then data, err = self.sessions.store:read("&" .. name) end
    local bag = not err and (data and decode(data) or not data and empty())
    if bag then return {name = name, bag = bag, revision = 1} end
    if not self.unreadable[name] then io.stderr:write("Could not load the cupboard of a tenant\n") end
    self.unreadable[name] = clock.now() + Cupboards.patience
end

-- The cupboard of an account, or nothing while its file is unreadable. Parcels without an order disappear from it.
function Cupboards:of(name)
    if not self.entries[name] and clock.now() >= (self.unreadable[name] or 0) then self.entries[name] = load(self, name) end
    local entry = self.entries[name]
    if entry and self.void and Parcels.take(entry.bag, self.void) > 0 then entry.revision = entry.revision + 1 end
    return entry
end

-- Put the things of a dead figure aside under a label. The next one of the account starts with an empty cupboard.
function Cupboards:archive(name, label)
    self.entries[name], self.unreadable[name] = nil, nil
    if self.sessions then self.sessions.store:archive("&" .. name, label) end
end

-- Whether things wait at the City Hall because their owner has no flat.
function Cupboards:stored(player)
    if self.leases:of(Roster.figure(player)) then return false end
    local entry = self:of(player.name)
    return entry ~= nil and next(entry.bag.slots) ~= nil
end

-- Everybody with a key opens the cupboard of a flat, a visitor does not. Without a flat the owner collects the things.
local function reachable(self, world, player)
    if Cupboard.collects(player) then return self:stored(player) and self:of(player.name) or nil end
    local unit = Cupboard.near(world, player)
    local lease = unit and self.leases.units[unit.id]
    if lease and Leases.holds(lease, Roster.figure(player)) then return self:of(Leases.account(lease.tenant)) end
end

-- The cupboard in front of somebody, if it has this name. "cupboard" stands for whichever it is.
function Cupboards:reach(world, player, key)
    local entry = reachable(self, world, player)
    return entry and (key == "cupboard" or key == entry.bag.key) and entry or nil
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

-- Save the person and the cupboard as one. Only after that the new state counts. The City Hall only hands things out.
function Cupboards:book(player, draft, entry, bag)
    if Cupboard.collects(player) and gains(entry.bag, bag) then return "counter" end
    draft.ground = nil
    local booked = book({[player] = draft}, function()
        return not self.sessions or self.sessions:saveWith(player, "&" .. entry.name, header .. Codec.encode(bag))
    end)
    if not booked then return "error" end
    entry.bag, entry.revision = bag, entry.revision + 1
end

return Cupboards
