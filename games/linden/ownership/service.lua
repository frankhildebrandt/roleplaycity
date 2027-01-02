-- Buying a car, fetching it, having it brought elsewhere and passing keys on. The server decides everything, the phone and the dealer only ask.
local City = require("games.linden.treasury.city")
local Flows = require("games.linden.treasury.flows")
local Lineage = require("games.linden.character.lineage")
local Lots = require("games.linden.berth.lots")
local Transfer = require("games.linden.berth.transfer")
local Dealers = require("games.linden.ownership.dealers")
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Register = require("games.linden.ownership.register")
local Road = require("games.linden.ownership.road")
local Roster = require("games.linden.jobs.roster")
local Palette = require("games.linden.palette")
local Tuning = require("games.linden.vehicles.tuning")
local Wire = require("games.linden.records.wire")
local models = require("games.linden.vehicles.catalog")
local nearby = require("games.linden.social.nearby")
local Ownership = {}

-- The numbers of everybody with a borrowed key. Their names are in the contacts of the owner, if at all.
local function holders(exchange, deed)
    local list = {}
    for figure in pairs(deed.keys) do
        local phone = exchange.directory.figures[figure]
        if phone then list[#list + 1] = phone.number end
    end
    table.sort(list)
    return list
end

-- Only the owner learns who else has a key.
function Ownership.tell(exchange, player)
    local figure, rows, now = Roster.figure(player), {}, clock.unix()
    player.keys = {}
    for i, deed in ipairs(exchange.sim.world.deeds:of(figure)) do
        local mine = deed.owner == figure
        player.keys[deed.plate] = true
        rows[i] = Wire.row(deed.plate, deed.kind, mine and 1 or 0, deed.car and deed.car.id or 0, deed.garage,
            deed.arrives and math.max(1, math.ceil(deed.arrives - now)) or 0,
            deed.impound and deed.impound.reason or "", deed.impound and deed.impound.locked and 1 or 0,
            unpack(mine and holders(exchange, deed) or {}))
    end
    exchange.send(player.id, "cars list\n" .. table.concat(Wire.fit(rows), "\n"))
end

-- Everybody with a key sees where the car is, and a note can tell them why that changed.
function Ownership.share(exchange, deed, note)
    for _, player in pairs(exchange.sim.players) do
        if player.phone and Register.opens(deed, Roster.figure(player)) then
            Ownership.tell(exchange, player)
            if note then exchange.send(player.id, ("cars %s %s"):format(note, deed.plate)) end
        end
    end
end

local share = Ownership.share

local function room(exchange, place, kind)
    local found, reason, stored = Road.room(exchange.sim.world, place, kind)
    for _, deed in ipairs(stored) do share(exchange, deed) end
    return found, reason
end

-- Everybody with a key sees the car on the road, whoever asked for it also hears that it is ready.
local function deliver(exchange, player, deed, found)
    Road.bring(exchange.sim.world, deed, found)
    share(exchange, deed)
    exchange.send(player.id, "cars ready " .. deed.plate)
end

function Ownership.join(exchange, player)
    local replaced = Lineage.replaced(player)
    if replaced then exchange.sim.world.deeds:inherit(replaced, Roster.figure(player)) end
    Ownership.tell(exchange, player)
end

-- Nobody opens the cars of a dead figure any more, and the keys it had borrowed are void. Its cars on the road stay where
-- they are, so the police can still have a look at them.
function Ownership.seal(exchange, figure)
    local deeds = exchange.sim.world.deeds
    for _, deed in ipairs(deeds:of(figure)) do
        local holders = deed.owner == figure and deed.keys or {[figure] = true}
        for holder in pairs(holders) do deeds:revoke(deed, holder) end
        if deed.owner == figure and deed.car then deed.car.locked = true end
    end
    for _, player in pairs(exchange.sim.players) do
        if player.phone then Ownership.tell(exchange, player) end
    end
end

-- Take money for the city only while the database can remember what it was for. Returns the reason why nothing was paid.
-- Work out everything that can fail beforehand and write down right afterwards what the money was for.
local function charge(exchange, player, draft, cents, purpose)
    if exchange.sim.world.deeds:offline() then return "error" end
    return City.charge(exchange, player, draft, cents, purpose)
end

-- Take no money before a bay and a number are free, and hand over nothing before the payment is safe.
function Ownership.buy(exchange, player, action, draft, commit)
    local id, kind, paint, quote = action:match("^car (%l+) (%d%d?) (%d%d?%d?) (%d+)$")
    local dealer, world = Garages.at(player), exchange.sim.world
    kind, paint = tonumber(kind), tonumber(paint)
    if not dealer or dealer.id ~= id then return "far" end
    local price = Dealers.price(dealer, kind)
    if not price or not Palette.palette[paint] then return "invalid" end
    if quote ~= tostring(price) then return "changed" end
    if draft.bank < price then return "funds" end
    local found, reason = room(exchange, dealer, kind)
    if not found then return reason end
    local fit = Tuning.decode(models[kind], Tuning.stock)
    fit.paint = paint
    local figure, code, condition = Roster.figure(player), Tuning.encode(fit), Dealers.condition(dealer)
    Flows.change(draft, "bank", -price, "dealer")
    if world.deeds:offline() or not commit(exchange.sim, player, draft) then return "error" end
    local deed = world.deeds:issue(figure, kind, code, condition, dealer.id)
    deliver(exchange, player, deed, found)
    return "delivered"
end

local function destination(id)
    for _, lot in ipairs(Lots) do if lot.id == id then return lot end end
end

-- Berth brings a parked car to another car park, from any place through the phone. The fee leaves the account first.
function Ownership.haul(exchange, player, action, draft)
    local id, quote, plate = action:match("^haul (%l+) (%d+) (.+)$")
    local deeds, lot = exchange.sim.world.deeds, destination(id)
    local deed = deeds.plates[plate]
    if not deed or not lot or deed.garage == id and not deed.car then return "invalid" end
    if not Register.opens(deed, Roster.figure(player)) then return "rights" end
    if deed.car then return "out" end
    if deed.impound then return "held" end
    if deed.arrives then return "transit" end
    local cents, minutes = Transfer.quote(Garages[deed.garage], lot)
    if quote ~= tostring(cents) then return "changed" end
    if draft.bank < cents then return "funds" end
    local arrival = math.floor(clock.unix()) + minutes * 60
    local reason = charge(exchange, player, draft, cents, "Überführung " .. plate)
    if reason then return reason end
    deeds:move(deed, id, arrival)
    share(exchange, deed)
    return "paid"
end

-- The police has a car towed. Everybody with a key hears about it.
function Ownership.tow(exchange, deed, reason, locked)
    local world = exchange.sim.world
    Road.store(world, deed, Impound.id)
    world.deeds:impound(deed, reason, locked)
    share(exchange, deed, "towed")
end

-- The police no longer needs a car. Its fee stays due.
function Ownership.free(exchange, deed)
    exchange.sim.world.deeds:impound(deed, deed.impound.reason, false)
    share(exchange, deed, "freed")
end

-- Pay at the counter of Hookline Recovery and get the car right away. Like a sale, it needs a free bay first.
function Ownership.redeem(exchange, player, action, draft)
    local quote, plate = action:match("^redeem (%d+) (.+)$")
    local deeds = exchange.sim.world.deeds
    local deed = deeds.plates[plate]
    if not deed or not deed.impound then return "invalid" end
    if not Register.opens(deed, Roster.figure(player)) then return "rights" end
    if Garages.at(player) ~= Impound then return "far" end
    if deed.impound.locked then return "locked" end
    local cents = Impound.reasons[deed.impound.reason].fee
    if quote ~= tostring(cents) then return "changed" end
    if draft.bank < cents then return "funds" end
    local found, reason = room(exchange, Impound, deed.kind)
    if not found then return reason end
    reason = charge(exchange, player, draft, cents, "Abschlepphof " .. plate)
    if reason then return reason end
    deeds:impound(deed)
    deliver(exchange, player, deed, found)
    return "paid"
end

-- Tell everybody with a key about the cars that have just been brought.
function Ownership.update(exchange)
    for _, deed in ipairs(exchange.sim.world.deeds:land(clock.unix())) do share(exchange, deed, "arrived") end
end

local verbs = {}

function verbs.fetch(exchange, player, deed)
    local place = Garages.at(player)
    if not place or place.id ~= deed.garage then return "far" end
    if deed.car then return "out" end
    if deed.impound then return "held" end
    if deed.arrives then return "transit" end
    local found, reason = room(exchange, place, deed.kind)
    if not found then return reason end
    deliver(exchange, player, deed, found)
end

-- Everybody gets out before the car leaves the street.
function verbs.park(exchange, player, deed)
    local world, car = exchange.sim.world, deed.car
    if not car or car.driver ~= player.id or car.speed ~= 0 or car.tumbling then return "stand" end
    local lot, fits = Garages.bay(car)
    if not fits then return "bay" end
    world.vehicles:clear(car)
    Road.store(world, deed, lot.id)
    share(exchange, deed)
    exchange.send(player.id, "cars parked " .. deed.plate)
end

-- A key changes hands in person, like cash.
function verbs.lend(exchange, player, deed, number)
    local peer = player.phone.contacts[number] and exchange:reach(player, number)
    if not peer then return "contact" end
    if peer.guest or not nearby(exchange.sim.world, player, peer) then return "near" end
    exchange.sim.world.deeds:grant(deed, Roster.figure(peer))
    share(exchange, deed)
    exchange.send(peer.id, "cars given " .. deed.plate)
end

function verbs.recall(exchange, player, deed, number)
    local phone = exchange.directory.numbers[number]
    if not phone or not deed.keys[phone.figure] then return "gone" end
    exchange.sim.world.deeds:revoke(deed, phone.figure)
    share(exchange, deed)
    if exchange.online[number] then Ownership.tell(exchange, exchange.online[number]) end
end

-- Everybody with a key may fetch and park the car, only the owner decides about the keys.
function Ownership.receive(exchange, player, data)
    local verb, number, plate = data:match("^(%l+) (%d*) ?(.+)$")
    local deed = plate and exchange.sim.world.deeds.plates[plate]
    if not verbs[verb] or not deed then return "invalid" end
    local figure = Roster.figure(player)
    if not Register.opens(deed, figure) or (verb == "lend" or verb == "recall") and deed.owner ~= figure then return "rights" end
    local reason = verbs[verb](exchange, player, deed, number)
    if not reason then exchange.send(player.id, "cars done " .. verb) end
    return reason
end

return Ownership
