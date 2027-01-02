-- Selling a private car to a contact nearby, or giving it away for nothing. The seller names a price, the buyer sees the
-- car and agrees or not. Money, owner and keys change together. `player.deal` is the own offer, `player.bid` the one
-- somebody else made. A guest role gets no offer.
local Economy = require("games.linden.economy.service")
local Money = require("games.linden.economy.money")
local Ownership = require("games.linden.ownership.service")
local Record = require("games.linden.economy.record")
local Register = require("games.linden.ownership.register")
local Roster = require("games.linden.jobs.roster")
local Slips = require("games.linden.ownership.sale.slips")
local Condition = require("games.linden.replication.condition")
local Doors = require("games.linden.vehicles.doors")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
local Sale = {patience = 60 * 60, leak = 20, nudge = 5}

-- Finish what a crash left halfway. Everything else was read from the database by now.
function Sale.start(exchange, database)
    local profiles, deeds = exchange.sim.profiles, exchange.sim.world.deeds
    if not deeds then return end
    exchange.slips = Slips.new(profiles and profiles.store, database)
    exchange.slips:resume(profiles and profiles.codec, function(sale)
        if deeds.history.known[sale.id] then return end
        if deeds.plates[sale.plate] then return deeds:sell(sale) end
        io.stderr:write(("Sold car %s is not in the database\n"):format(sale.plate))
    end)
end

-- Why nobody can sell a car right now: it is in the yard, a driver of Berth has it, or somebody uses it.
function Sale.obstacle(deed)
    if deed.impound then return "held" end
    if deed.arrives then return "transit" end
    local car = deed.car
    if car and (next(car.riders or {}) or car.speed ~= 0 or car.tumbling) then return "driven" end
end

-- Parts, dents and broken doors have to be as the buyer saw them, and the tank may only lose a little.
local function altered(offer, deed)
    local before, now = Condition.read(offer.condition, 1), Condition.read(deed.condition, 1)
    local energy = function(value) return math.floor(value / 2^30) % 1024 end
    return offer.code ~= deed.code or offer.doors ~= Doors.broken(deed) or before % 2^30 ~= now % 2^30
        or math.abs(energy(before) - energy(now)) > Sale.leak
end

-- Where the buyer sees the car: in this garage, or on the road.
local function place(deed)
    return deed.car and "" or deed.garage
end

-- Whether the car left the place of the offer. On the road a bump of a few metres does not matter.
local function moved(offer, deed)
    local car = deed.car
    return place(deed) ~= offer.place or car ~= nil and (car.x - offer.x)^2 + (car.z - offer.z)^2 > Sale.nudge^2
end

-- The person behind a number that the seller has in the contacts, unless one of the two blocked the other.
local function partner(exchange, seller, number)
    local contact = seller.phone.contacts[number]
    return contact and not contact.blocked and exchange:reach(seller, number)
end

-- Why an open offer no longer counts, whatever the buyer wants.
local function ended(exchange, offer)
    local seller, buyer, deed = offer.seller, offer.buyer, offer.deed
    if exchange.sim.tick >= offer.expires then return "timeout" end
    if seller.state.cuffs or buyer.state.cuffs or partner(exchange, seller, buyer.number) ~= buyer then return "offline" end
    if deed.owner ~= Roster.figure(seller) or moved(offer, deed) then return "changed" end
end

-- The real name is only for the register of the police. The other side gets the number.
local function called(player)
    return player.characterName or player.name
end

local function finish(offer)
    offer.seller.deal, offer.buyer.bid = nil, nil
end

local function withdraw(exchange, offer, reason)
    finish(offer)
    exchange.send(offer.seller.id, "deal over sale " .. reason)
    exchange.send(offer.buyer.id, "deal over bid " .. reason)
end

-- The price is a canonical count of cents. Nothing is a price as well.
local function price(text)
    return text == "0" and 0 or Money.read(text)
end

local verbs = {}

function verbs.offer(exchange, player, data)
    local number, amount, plate = data:match("^(%d+) (%d+) (.+)$")
    local world, cents = exchange.sim.world, price(amount)
    local deed = plate and world.deeds.plates[plate]
    if not deed or not cents then return "invalid" end
    if deed.owner ~= Roster.figure(player) then return "rights" end
    local reason = Sale.obstacle(deed)
    if reason then return reason end
    local peer = partner(exchange, player, number)
    if not peer then return "contact" end
    if peer.guest or not nearby(world, player, peer) then return "near" end
    if peer.economy.rest > 0 then return "busy" end
    if player.deal or peer.bid then return "pending" end
    if Register.pending(deed) then return "wait" end
    if deed.car then world.deeds:note(deed) end
    exchange.offers = (exchange.offers or 0) + 1
    local offer = {id = exchange.offers, seller = player, buyer = peer, deed = deed, cents = cents, place = place(deed),
                   x = deed.car and deed.car.x, z = deed.car and deed.car.z,
                   code = deed.code, condition = deed.condition, doors = Doors.broken(deed), expires = exchange.sim.tick + Sale.patience}
    player.deal, peer.bid = offer, offer
    exchange.send(player.id, "deal open " .. Wire.row(cents, number, plate))
    exchange.send(peer.id, "deal bid " .. Wire.row(offer.id, cents, player.number, plate, deed.kind, offer.place, deed.condition,
        offer.doors, deed.code))
end

function verbs.cancel(exchange, player)
    if player.deal then withdraw(exchange, player.deal, "cancelled") end
end

function verbs.decline(exchange, player)
    if player.bid then withdraw(exchange, player.bid, "declined") end
end

function Sale.receive(exchange, player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    if not verbs[verb] then return "invalid" end
    return verbs[verb](exchange, player, detail)
end

-- The car and its keys go to the buyer. Everybody who had a key learns that it no longer fits.
local function hand(exchange, slip)
    local sale, deeds, list = slip.sale, exchange.sim.world.deeds, {}
    local deed = deeds.plates[sale.plate]
    for _, player in pairs(exchange.sim.players) do
        local figure = player.phone and Roster.figure(player)
        if figure and (figure == sale.buyer or Register.opens(deed, figure)) then list[#list + 1] = player end
    end
    slip.job = deeds:sell(sale)
    for _, player in ipairs(list) do Ownership.tell(exchange, player) end
end

-- Write a slip, move the money and then the car. The slip stays until the database has the sale.
local function settle(exchange, offer, drafts, commit)
    local seller, buyer, deeds = offer.seller, offer.buyer, exchange.sim.world.deeds
    local slip = {
        sale = {id = deeds.history.serial + 1, plate = offer.deed.plate, seller = Roster.figure(seller),
                buyer = Roster.figure(buyer), sellerName = called(seller), buyerName = called(buyer),
                at = math.floor(clock.unix())},
        sellerAccount = seller.name, sellerRevision = Record.next(seller.economy),
        buyerAccount = buyer.name, buyerRevision = Record.next(buyer.economy),
    }
    if deeds:offline() or not exchange.slips:open(slip) then return false end
    local paid = commit(exchange.sim, buyer, drafts.buyer, seller, drafts.seller)
    if paid then hand(exchange, slip) end
    exchange.slips:update()
    return paid
end

-- The buyer pays from the account. Nothing changes unless all of it does. The id makes sure that the buyer saw this offer.
function Sale.accept(exchange, player, action, draft, commit)
    local offer = player.bid
    if not offer or action ~= "deal " .. offer.id then return "gone" end
    local seller, deed, plate = offer.seller, offer.deed, offer.deed.plate
    local reason = ended(exchange, offer)
    if reason then
        withdraw(exchange, offer, reason)
        return "gone"
    end
    reason = Sale.obstacle(deed)
    if reason then return reason end
    if not nearby(exchange.sim.world, player, seller) then return "near" end
    if deed.car then exchange.sim.world.deeds:note(deed) end
    if altered(offer, deed) then
        withdraw(exchange, offer, "changed")
        return "gone"
    end
    local credit = Record.copy(seller.economy)
    local status = offer.cents == 0 and "paid" or Money.move(draft, "bank", credit, "bank", offer.cents)
    if status ~= "paid" then return status end
    if not settle(exchange, offer, {buyer = draft, seller = credit}, commit) then return "error" end
    finish(offer)
    if offer.cents > 0 then exchange.send(seller.id, ("econ credit bank %d %s"):format(offer.cents, player.number)) end
    Economy.keys(exchange, seller)
    exchange.send(seller.id, "deal sold " .. Wire.row(plate, player.number))
    exchange.send(player.id, "deal bought " .. plate)
    exchange.police:refresh()
    return status
end

-- Somebody leaves or faints.
function Sale.interrupt(exchange, player)
    if player.deal then withdraw(exchange, player.deal, "offline") end
    if player.bid then withdraw(exchange, player.bid, "offline") end
end

-- End the offers that no longer count, also if nobody answers.
function Sale.update(exchange)
    exchange.slips:update()
    for _, player in pairs(exchange.sim.players) do
        local reason = player.deal and ended(exchange, player.deal)
        if reason then withdraw(exchange, player.deal, reason) end
    end
end

return Sale
