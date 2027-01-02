local Bell = require("games.linden.tenancy.bell")
local Boxes = require("games.linden.tenancy.boxes")
local City = require("games.linden.treasury.city")
local Cupboards = require("games.linden.tenancy.cupboards")
local Leases = require("games.linden.klint.homes.leases")
local Lineage = require("games.linden.character.lineage")
local Restraint = require("games.linden.police.restraint")
local Roster = require("games.linden.jobs.roster")
local Shelter = require("games.linden.ownership.shelter")
local Shutters = require("games.linden.tenancy.shutters")
local Units = require("games.linden.tenancy.units")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
local rent = require("games.linden.tenancy.rent").quote
local Spot = require("games.linden.tenancy.spot")
local settle = require("games.linden.tenancy.threshold")
-- Renting a flat, a garage or a container of the city for 30 days, its lock, its keys and the end of the contract. The
-- server decides everything, the phone only asks. Every payment is a request of the tenant, nothing ever leaves the
-- account by itself.
-- The last hours in which the tenant hears that the contract runs out.
local Tenancy = {page = 300, warnings = {72, 24, 1}}
Tenancy.__index = Tenancy

function Tenancy.new(exchange)
    local leases = exchange.sim.world.leases
    local cupboards = Cupboards.new(exchange.sim.profiles, leases, exchange.sim.world.objects, exchange.errands.void)
    local self = setmetatable({exchange = exchange, leases = leases, bell = Bell.new(exchange), cupboards = cupboards}, Tenancy)
    Shutters.prepare(exchange.sim.world)
    self:expire()
    return self
end

local function state(lease)
    return not lease and "free" or lease.locked and "locked" or "open"
end

-- Everybody sees what is rented and locked, but never by whom.
local function announce(self, id)
    local message = ("homes units\n%s\t%s"):format(id, state(self.leases.units[id]))
    for _, player in pairs(self.exchange.sim.players) do
        if player.phone then self.exchange.send(player.id, message) end
    end
end

-- After a contract begins or ends, the door of a garage takes the position that belongs to it.
local function follow(self, id)
    local box = Boxes.byId[id]
    if box then Shutters.follow(self.exchange.sim.world, box) end
    announce(self, id)
end

local function city(self, player)
    local rows = {}
    for id, lease in pairs(self.leases.units) do rows[#rows + 1] = id .. "\t" .. state(lease) end
    self.exchange.send(player.id, "homes city")
    for from = 1, #rows, Tenancy.page do
        self.exchange.send(player.id, "homes units\n" .. table.concat(rows, "\n", from, math.min(#rows, from + Tenancy.page - 1)))
    end
end

-- Only numbers. Each phone names them from its own contact book.
local function holders(self, lease)
    local list = {}
    for figure in pairs(lease.keys) do
        local phone = self.exchange.directory.figures[figure]
        if phone then list[#list + 1] = phone.number end
    end
    table.sort(list)
    return list
end

-- What waits at the City Hall.
local function waiting(self, player)
    local rows = {}
    for i, entry in ipairs(self.cupboards:waiting(player.name)) do rows[i] = Wire.row(entry.bag.key, entry.unit, entry.place) end
    self.exchange.send(player.id, "homes waiting\n" .. table.concat(Wire.fit(rows), "\n"))
end

-- Everything somebody has a key to. Only the tenant learns until when and who else has one.
function Tenancy:tell(player)
    local figure, rows, now = Roster.figure(player), {}, clock.unix()
    for id, lease in pairs(self.leases.units) do
        if lease.tenant == figure then
            rows[#rows + 1] = Wire.row(id, 1, math.max(0, math.floor(lease.ends - now)), unpack(holders(self, lease)))
        elseif lease.keys[figure] then
            rows[#rows + 1] = Wire.row(id, 0, 0)
        end
    end
    table.sort(rows)
    self.exchange.send(player.id, "homes mine\n" .. table.concat(Wire.fit(rows), "\n"))
    waiting(self, player)
end

local function online(self, figure)
    local phone = self.exchange.directory.figures[figure]
    return phone and self.exchange.online[phone.number]
end

local function note(self, player, word, lease)
    self.exchange.send(player.id, ("homes note %s %s"):format(word, lease.unit))
end

-- Say once per threshold that a contract runs out, and again after every login.
local function remind(self, player)
    for _, lease in ipairs((self.leases:all(Roster.figure(player)))) do
        local left, step = lease.ends - clock.unix(), 0
        for i, hours in ipairs(Tenancy.warnings) do if left <= hours*3600 then step = i end end
        if step > (lease.reminded or 0) then
            self.exchange.send(player.id, ("homes due %d %s"):format(math.max(0, math.floor(left)), lease.unit))
        end
        lease.reminded = step
    end
end

-- The unit falls back to the city and its door opens to everybody. Nobody inside has to leave.
local function vacate(self, lease)
    local keys = lease.keys
    local box = Boxes.byId[lease.unit]
    self.bell:silence(lease)
    self.leases:finish(lease)
    if box then Shelter.clear(self.exchange.sim.world, box) end
    follow(self, lease.unit)
    for figure in pairs(keys) do
        local peer = online(self, figure)
        if peer then
            note(self, peer, "lost", lease)
            self:tell(peer)
        end
    end
end

-- A tenant who was away hears at the next login which contracts are over.
local function ended(self, player)
    local _, over = self.leases:all(Roster.figure(player))
    for _, lease in ipairs(over) do
        self.leases:forget(lease)
        self.exchange.send(player.id, "homes ended " .. lease.unit)
    end
end

function Tenancy:expire()
    for _, lease in ipairs(self.leases:due(clock.unix())) do
        vacate(self, lease)
        local player = online(self, lease.tenant)
        if player then
            ended(self, player)
            self:tell(player)
        end
    end
end

-- A guest role starts and ends where the own figure stands. That one was let in before, unless somebody else has rented the
-- flat or garage meanwhile.
local function welcome(self, player)
    local own = player.recalled
    return player.guest or own and own.lease == Spot.lease(self.exchange.sim.world, player)
end

function Tenancy:join(player)
    local figure, replaced = Roster.figure(player), Lineage.replaced(player)
    if replaced then self.leases:inherit(replaced, figure) end
    for _, lease in ipairs((self.leases:all(figure))) do lease.reminded = nil end
    city(self, player)
    ended(self, player)
    self:tell(player)
    remind(self, player)
    if not welcome(self, player) then settle(self.exchange.sim, player) end
end

-- The dead rent nothing and give back every key. Everything they had falls back to the city.
function Tenancy:clear(figure)
    local running, over = self.leases:all(figure)
    for _, lease in ipairs(running) do vacate(self, lease) end
    for _, list in ipairs({running, over}) do for _, lease in ipairs(list) do self.leases:forget(lease) end end
    self.leases:surrender(figure)
    for _, player in pairs(self.exchange.sim.players) do if player.phone then self:tell(player) end end
end

function Tenancy:leave(player)
    self.bell:leave(player)
end

function Tenancy:update()
    self:expire()
    self.bell:update()
    for _, player in pairs(self.exchange.sim.players) do
        if player.phone then
            remind(self, player)
            if self.cupboards:changed(player.name) then waiting(self, player) end
        end
    end
end

-- Save a changed cupboard. Its owner hears when nothing waits in it at the City Hall any more.
function Tenancy:store(player, draft, entry, bag)
    local failure = self.cupboards:book(player, draft, entry, bag)
    if not failure and player.name == entry.name and not next(bag.slots) then self:tell(player) end
    return failure
end

function Tenancy:ring(player, door)
    local lease = self.leases.units[door.unit.id]
    if lease then self.bell:ring(player, lease, door) end
end

-- Move the door of the garage in front of somebody. It takes a key, but from inside everybody gets out. Nothing at a place
-- without a door they may move. With "busy" the key has something else to do here, and only the way out comes first.
function Tenancy:shutter(player, busy)
    local unit, inside = Shutters.near(player)
    local world, lease = self.exchange.sim.world, unit and self.leases.units[unit.id]
    if not lease then return end
    local own, raise = Leases.holds(lease, Roster.figure(player)), lease.locked
    if not own and not (raise and inside) or busy and not raise then return end
    if not Restraint.reaches(player.state, raise and "open" or "close", world.vehicles:guarded(player)) then return end
    if not raise and (player.state.cuffs or Shutters.public(world, unit)
        or not Shutters.clear(world, unit, world.players)) then return false end
    self.leases:lock(lease, not raise)
    follow(self, unit.id)
    if raise then Shelter.open(self.exchange, unit, player) else Shelter.close(self.exchange, unit) end
    return true
end

-- Whoever has a key turns it from either side. An open door locks as soon as it has fallen shut.
function Tenancy:lock(player, door)
    local lease = self.leases.units[door.unit.id]
    if not lease or not Leases.holds(lease, Roster.figure(player)) then return false end
    self.leases:lock(lease, not lease.locked)
    announce(self, lease.unit)
    return true
end

-- Take money only while the database can remember what it was for. Work out everything that can fail beforehand and write
-- down right afterwards what the money was for. The rent goes to the city. Returns the reason why nothing was paid.
local function charge(self, player, draft, cents, unit)
    if draft.bank < cents then return "funds" end
    if self.leases:offline() then return "error" end
    return City.charge(self.exchange, player, draft, cents, "Miete " .. unit)
end

local payments = {}

-- A unit is rented on the spot. Two people at once get one after the other, so the second one finds it taken.
function payments.rent(self, player, id, quote, draft)
    local unit = Units.get(id)
    if not unit then return "invalid" end
    if Units.at(self.exchange.sim.world, player) ~= unit then return "far" end
    if self.leases.units[id] then return "taken" end
    local figure = Roster.figure(player)
    if #self.leases:all(figure) >= Leases.limit then return "many" end
    local cents = rent(unit)
    if quote ~= tostring(cents) then return "changed" end
    local reason = charge(self, player, draft, cents, id)
    if reason then return reason end
    local lease = self.leases:sign(figure, unit, math.floor(clock.unix()))
    -- The door of a garage stays up, so it cannot fall onto somebody or an unknown car.
    if unit.door then self.leases:lock(lease, false) end
    follow(self, id)
    self:tell(player)
    return "paid"
end

-- The tenant extends from any place, at most once ahead.
function payments.extend(self, player, id, quote, draft)
    local lease = self.leases:of(Roster.figure(player), id)
    local left = lease and lease.ends - clock.unix() or 0
    if left <= 0 then return "over" end
    if left > Leases.term then return "early" end
    local cents = rent(Units.get(id))
    if quote ~= tostring(cents) then return "changed" end
    local reason = charge(self, player, draft, cents, lease.unit)
    if reason then return reason end
    self.leases:extend(lease)
    self:tell(player)
    return "paid"
end

function Tenancy:pay(player, action, draft)
    local quote, verb, id = action:match("^home (%d+) (%l+) ([%w/_%-]+)$")
    if not payments[verb] or not player.phone then return "invalid" end
    return payments[verb](self, player, id, quote, draft)
end

local verbs = {}

-- A key changes hands in person, like cash. A guest role keeps none.
function verbs.lend(self, player, id, number)
    local lease = self.leases:of(Roster.figure(player), id)
    local peer = player.phone.contacts[number] and self.exchange:reach(player, number)
    if not lease then return "over" end
    if not peer then return "contact" end
    if peer.guest or not nearby(self.exchange.sim.world, player, peer) then return "near" end
    local figure, count = Roster.figure(peer), 0
    for _ in pairs(lease.keys) do count = count + 1 end
    if lease.keys[figure] then return end
    if count >= Leases.most then return "keys" end
    self.leases:grant(lease, figure)
    self:tell(player)
    self:tell(peer)
    note(self, peer, "given", lease)
end

-- Taking a key back works from any place, also while its holder is away.
function verbs.recall(self, player, id, number)
    local lease, phone = self.leases:of(Roster.figure(player), id), self.exchange.directory.numbers[number]
    if not lease or not phone or not lease.keys[phone.figure] then return "gone" end
    self.leases:revoke(lease, phone.figure)
    self:tell(player)
    local peer = self.exchange.online[number]
    if peer then
        note(self, peer, "lost", lease)
        self:tell(peer)
    end
end

-- The tenant leaves early. The rest of the month is not paid back.
function verbs.quit(self, player, id)
    local lease = self.leases:of(Roster.figure(player), id)
    if not lease then return "over" end
    vacate(self, lease)
    self.leases:forget(lease)
    self:tell(player)
end

function verbs.admit(self, player, ticket) return self.bell:admit(player, ticket) end
function verbs.decline(self, player, ticket) return self.bell:decline(player, ticket) end

-- What has to outlast a restart is refused while the database cannot remember it. The bell and the lock go on.
local lasting = {lend = true, recall = true, quit = true}

function Tenancy:receive(player, data)
    local verb, subject, number = data:match("^(%l+) ?([%w/_%-]*) ?(%d*)$")
    if not verbs[verb] then return "invalid" end
    if lasting[verb] and self.leases:offline() then return "offline" end
    local reason = verbs[verb](self, player, subject, number)
    if not reason then self.exchange.send(player.id, "homes done " .. verb) end
    return reason
end

return Tenancy
