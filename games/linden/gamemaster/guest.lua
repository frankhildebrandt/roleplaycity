-- A game master plays somebody else for a while. The own figure is saved first and leaves the world like at a logout. It
-- comes back from the same record, so a crash during the role changes nothing for it. The guest has a pseudonym and a
-- phone number of its own, owns nothing and is never saved.
local Alias = require("games.linden.cast.alias")
local Bags = require("games.linden.economy.bags")
local Characters = require("games.linden.character.service")
local Closet = require("games.linden.closet")
local Record = require("games.linden.economy.record")
local Spot = require("games.linden.tenancy.spot")
local Swap = require("games.linden.cast.swap")
local Guest = {}

local function taken(sim, alias)
    for _, other in pairs(sim.players) do
        if other.name == alias then return true end
    end
    return false
end

local function penniless()
    local economy = Record.new()
    economy.cash, economy.bank, economy.pocket = 0, 0, Bags.new("pocket")
    return economy
end

-- The guest stands where the own figure stood. It remembers whom it stands in for and what that person was working on.
local function create(sim, player, order)
    local guest = sim.game.spawn(player.id, Alias.role(order.name))
    guest.guest = {name = player.name, characterName = player.characterName, hotline = player.hotline,
                   unit = player.unit and player.unit.state, lease = Spot.lease(sim.world, player)}
    guest.x, guest.z, guest.yaw, guest.state.floor, guest.restored = player.x, player.z, player.yaw, player.state.floor, true
    guest.created, guest.characterAge, guest.characterName = true, order.age, order.name
    guest.state.look, guest.closet, guest.economy = order.look, Closet.from(order.look), penniless()
    guest.whitelisted = player.whitelisted
    return guest
end

-- The next time somebody plays this role it starts without the cuffs and the open fines of the last time.
function Guest.unbind(exchange, guest)
    local bonds = exchange.police.bonds
    if guest.state.cuffs then bonds:cuff(guest) end
    if bonds:zone(guest.number) then bonds:watch(guest) end
    exchange.records:acquit(guest)
end

-- Returns the guest, or nothing and the reason. A crash may have left the cuffs and the fines of the last time.
function Guest.begin(exchange, player, order)
    local sim = exchange.sim
    local reason = Swap.refusal(exchange, player)
    if reason then return nil, reason end
    if not Characters.wearable(order.look) then return nil, "invalid" end
    if taken(sim, Alias.role(order.name)) then return nil, "taken" end
    if not sim.profiles or not sim.profiles:save(player) then return nil, "error" end
    local guest = Swap.hand(sim, player, create(sim, player, order), "guest")
    Guest.unbind(exchange, guest)
    return guest
end

-- Returns the own figure, or nothing while there is no room for it.
function Guest.finish(exchange, guest)
    local own, fresh = guest.guest, exchange.sim.profiles:recall(exchange.sim, guest)
    if not fresh then return nil, "place" end
    Swap.hand(exchange.sim, guest, fresh, "returned")
    if own.hotline then exchange.hotline:sign(fresh, true) end
    if own.unit then
        exchange.records.units:update()
        exchange.records.units:set(fresh, own.unit)
    end
    return fresh
end

-- Nobody pays or feeds a guest. Its time online and its needs stand still.
function Guest.sustain(guest)
    local e = guest.economy
    e.online, e.hunger, e.thirst = 0, 0, 0
end

-- The role as an order, with the clothes the guest wears now.
function Guest.order(guest)
    return {verb = "role", age = guest.characterAge, look = guest.state.look, name = guest.characterName}
end

return Guest
