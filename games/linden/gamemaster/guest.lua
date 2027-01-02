-- A game master plays somebody else for a while. The own figure is saved first and leaves the world like at a logout. It
-- comes back from the same record, so a crash during the role changes nothing for it. The guest has a pseudonym and a
-- phone number of its own, owns nothing and is never saved.
local Actions = require("games.linden.economy.actions")
local Alias = require("games.linden.gamemaster.alias")
local Bags = require("games.linden.economy.bags")
local Characters = require("games.linden.character.service")
local Closet = require("games.linden.closet")
local Reach = require("games.linden.aid.reach")
local Record = require("games.linden.economy.record")
local Guest = {}

-- Why somebody cannot leave the own figure behind right now, or nothing. What a logout would take away has to be settled
-- before.
local function refusal(exchange, player)
    if player.economy.rest > 0 or player.wounds or player.injury then return "hurt" end
    if player.rental or player.jobCar or player.admin and player.admin.car then return "vehicle" end
    if player.guest or not Reach.free(player) or Actions.handsBusy(player) or player.wading or player.meal
        or exchange.police:working(player) then return "busy" end
end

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
    local guest = sim.game.spawn(player.id, Alias.of(order.name))
    guest.account = player.name
    guest.guest = {name = player.name, characterName = player.characterName, hotline = player.hotline,
                   unit = player.unit and player.unit.state}
    guest.x, guest.z, guest.yaw, guest.state.floor, guest.restored = player.x, player.z, player.yaw, player.state.floor, true
    guest.created, guest.characterAge, guest.characterName = true, order.age, order.name
    guest.state.look, guest.closet, guest.economy = order.look, Closet.from(order.look), penniless()
    guest.whitelisted = player.whitelisted
    return guest
end

-- Hand the connection over to another figure and return it.
local function swap(sim, player, fresh, status)
    Characters.join(fresh)
    sim.game.arrive(sim.world, fresh, sim.players, player)
    sim:replace(player, fresh, status)
    return fresh
end

-- Returns the guest, or nothing and the reason.
function Guest.begin(exchange, player, order)
    local sim = exchange.sim
    local reason = refusal(exchange, player)
    if reason then return nil, reason end
    if not Characters.wearable(order.look) then return nil, "invalid" end
    if taken(sim, Alias.of(order.name)) then return nil, "taken" end
    if not sim.profiles or not sim.profiles:save(player) then return nil, "error" end
    return swap(sim, player, create(sim, player, order), "guest")
end

-- Returns the own figure, or nothing while there is no room for it.
function Guest.finish(exchange, guest)
    local own, fresh = guest.guest, exchange.sim.profiles:recall(exchange.sim, guest)
    if not fresh then return nil, "place" end
    swap(exchange.sim, guest, fresh, "returned")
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

-- The next time somebody plays this role it starts without the cuffs of the last time.
function Guest.unbind(exchange, guest)
    local bonds = exchange.police.bonds
    if guest.state.cuffs then bonds:cuff(guest) end
    if bonds:zone(guest.number) then bonds:watch(guest) end
end

-- The role as an order, with the clothes the guest wears now.
function Guest.order(guest)
    return {verb = "role", age = guest.characterAge, look = guest.state.look, name = guest.characterName}
end

return Guest
