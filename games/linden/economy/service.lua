local Aid = require("games.linden.aid")
local Care = require("games.linden.combat.care")
local Combat = require("games.linden.combat")
local Closet = require("games.linden.closet")
local Carried = require("games.linden.economy.carried")
local Consume = require("games.linden.consume")
local City = require("games.linden.treasury.city")
local Conditions = require("games.linden.economy.conditions")
local Actions = require("games.linden.economy.actions")
local Bills = require("games.linden.business.bills")
local Assistance = require("games.linden.vehicles.assistance")
local book = require("games.linden.economy.booking")
local Flows = require("games.linden.treasury.flows")
local Gear = require("games.linden.gear")
local Handling = require("games.linden.ground.handling")
local Influence = require("games.linden.influence")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Payroll = require("games.linden.jobs.payroll")
local Places = require("games.linden.economy.places")
local Purchase = require("games.linden.closet.purchase")
local Record = require("games.linden.economy.record")
local Recovery = require("games.linden.economy.recovery")
local Till = require("games.linden.business.till")
local Wages = require("games.linden.business.wages")
local Wounds = require("games.linden.combat.wounds")
local nearby = require("games.linden.social.nearby")
-- A tailored piece names its content and up to 48 letters, which leaves room below the packet limit.
local Service = {order = 240}

local changed = {paid = true, moved = true, bought = true, sold = true, bound = true}

-- What passengers can do in their seat.
local uses = {use = true, risk = true, quick = true}

-- Only a returning owner with bindings needs a revision before opening the inventory.
local function keys(exchange, player)
    if next(player.economy.quick) then
        exchange.send(player.id, "econ keys " .. player.economy.revision)
    end
end

-- The owner's client keeps its copy of the closet and only needs the entries behind it.
local function hang(exchange, player)
    local first = (player.closetSent or 0) + 1
    for from = first, #player.closet, Closet.page do
        local page = {unpack(player.closet, from, math.min(#player.closet, from + Closet.page - 1))}
        exchange.send(player.id, ("closet %d\n%s"):format(from, Closet.encode(page)))
    end
    player.closetSent = #player.closet
end

-- Reconnecting during the last warning must not silently skip it.
function Service.join(exchange, player)
    if not player.created then return end
    if player.closet then hang(exchange, player) end
    local e = player.economy
    player.state.influence = Wounds.visible(player) or Influence.visible(e)
    if e.rest > 0 then
        Recovery.resume(player)
        return exchange.send(player.id, Recovery.countdown(player))
    end
    Conditions.resume(exchange, player)
    keys(exchange, player)
    if e.risk > 0 then return exchange.send(player.id, "econ note danger") end
    for _, key in ipairs({"thirst", "hunger"}) do
        if Needs.percent(e, key) >= Needs.critical then return exchange.send(player.id, "econ note critical" .. key) end
    end
end

-- Both characters stay on the old revision if the store cannot commit the proposed balances.
local function commit(sim, player, draft, peer, credit)
    local drafts, profiles = {[player] = draft}, sim.profiles
    if peer then drafts[peer] = credit end
    return book(drafts, function()
        if not profiles then return true end
        if peer then return profiles:savePair(player, peer) end
        return profiles:save(player)
    end)
end

-- The state as its owner's client reads it: the result, the counter they stand at, all their things and the open bag.
local function report(exchange, player, status, here)
    return ("state %s %s %s %s"):format(status, here or "-", Record.encode(player.economy), Handling.describe(exchange, player))
end

-- Show a person what somebody else has changed about them.
function Service.show(exchange, player)
    exchange.send(player.id, "econ " .. report(exchange, player, "ready", Places.at(exchange.sim.world, player)))
end

-- Save what somebody else changed about a person and show it to them.
function Service.book(exchange, player, draft)
    if not commit(exchange.sim, player, draft) then return false end
    Service.show(exchange, player)
    return true
end

-- Pay only a figure from the own contact book. Never resolve a payment by a reusable network slot. A transfer works
-- from any place through the phone, cash changes hands in person.
local function transfer(exchange, player, draft, verb, number, amount)
    local sim = exchange.sim
    local peer = player.phone.contacts[number] and exchange:reach(player, number)
    if not peer then return "contact" end
    if verb == "give" and (Actions.busy(peer) or not nearby(sim.world, player, peer)) then return "near" end
    local source = verb == "give" and "cash" or "bank"
    local credit = Record.copy(peer.economy)
    local status = Money.move(draft, source, credit, source, Money.read(amount))
    if status ~= "paid" then return status end
    if not commit(sim, player, draft, peer, credit) then return "error" end
    exchange.send(peer.id, ("econ credit %s %s %s"):format(source, amount, player.number))
    keys(exchange, peer)
    return status
end

-- A fine goes to the city. The files only call it settled once both sides are saved.
local function fine(exchange, player, draft, id)
    local records = exchange.records
    if not City.recall(exchange) then return "error" end
    local bill = records.tickets:bill(player.number, tonumber(id))
    if not bill then return "settled" end
    if draft.bank < bill.cents then return "funds" end
    if records.tickets:offline() then return "error" end
    local reason = City.charge(exchange, player, draft, bill.cents, City.fine:format(bill.id))
    if reason then return reason end
    records:settle(player, bill)
    return "paid"
end

-- The article in the field that a request names. Nothing in the locker or on the ground can be used from there.
local function named(player, action)
    local name, slot = action:match("^use ([%w_%-]+) ([1-9]%d?%d?)$")
    local bag, root = Carried.container(player.economy, name)
    local thing = bag and root ~= "locker" and bag.slots[tonumber(slot)]
    return thing and thing.id
end

-- A weapon is taken in the hand instead of being used up. Its place in the bag stays the same. A bandage takes time and
-- is used up at the end.
local function equipment(exchange, player, action)
    if action == "draw" then return Combat.sheathe(player) end
    local key = action:match("^quick ([1-8])$")
    local id
    if key then id = player.economy.quick[tonumber(key)] else id = named(player, action) end
    return id and (Combat.toggle(player, id) or Aid.use(exchange, player, id))
end

-- Why a remedy would be wasted, or nothing.
local function refuse(player, good)
    return good.care and Care.refuse(player, good.care, Wounds.hurt)
end

-- Book an article as used up. A remedy works right after the payment, before anything else that could fail. An
-- overdose relieves nothing.
local function consume(exchange, player, draft, good, status)
    local refusal = refuse(player, good)
    if refusal then return refusal end
    if not commit(exchange.sim, player, draft) then return "error" end
    if not good.care or status ~= "used" then return status end
    status = Care.begin(player, good.care)
    if exchange.sim.profiles then exchange.sim.profiles:save(player) end
    return status
end

-- Somebody has just finished an article. Only now it takes effect. If that fails they still have it.
function Service.swallow(exchange, player, meal)
    local draft = Record.copy(player.economy)
    local place = Consume.place(draft, meal)
    local status, good = "missing", nil
    if place then
        status, good = Needs.consume(draft, place.bag, place.slot, meal.confirmed and draft.effect ~= nil)
    end
    if good then status = consume(exchange, player, draft, good, status) end
    if player.economy ~= draft then return exchange.send(player.id, "econ meal " .. status) end
    exchange.send(player.id, "econ " .. report(exchange, player, status, Places.at(exchange.sim.world, player)))
end

-- Everything that moves, uses up, buys or sells things, including those in an open bag on the ground. Using something up
-- only begins here, see Service.swallow for its end. A business saves what it sells together with the customer.
local function handle(exchange, player, draft, here, action, revision)
    local entry, arms = Handling.attach(exchange, player, draft)
    local status = Handling.request(exchange, player, draft, here, action)
    if status then return status end
    local till, good, bag, slot = Till.at(exchange, player, here)
    status, good, bag, slot = Actions.apply(draft, here, action, till)
    if good then return refuse(player, good) or Consume.begin(player, good.id, bag, slot, status == "danger") end
    if changed[status] then
        local save = till and till.cart and function() return till:sell(player, draft) end or commit
        return Handling.settle(exchange, player, draft, entry, revision, save, arms) or status
    end
    return Handling.stale(entry, revision) and "changed" or status
end

local function request(exchange, player, here, data)
    if data == "conway" then return "ready" end
    if player.state.cuffs and not data:match("^%d+ fine ") then return "busy" end
    if data == "view" or data:match("^view [%w_%-]+$") then return Handling.open(exchange, player, data:match(" (.+)$")) end
    local revision, ground, action = data:match("^(%d+)%.?(%d*) (.+)$")
    local fashion = revision and Purchase.handles(action)
    if not revision or #data > (fashion and Service.order or 96) then return "invalid" end
    if revision ~= tostring(player.economy.revision) then return "changed" end
    local draft = Record.copy(player.economy)
    if fashion then return Purchase.request(exchange.sim, player, action, draft, commit) end
    if action:sub(1, 8) == "service " then return Assistance.buy(exchange.sim, player, action, draft, commit) end
    local verb, number, amount = action:match("^(%a+) (%d+) (%d+)$")
    if verb == "wire" then return transfer(exchange, player, draft, verb, number, amount) end
    local bill = action:match("^fine (%d+)$")
    if bill then return fine(exchange, player, draft, bill) end
    local job, id, source = action:match("^invoice (%d+) (%d+) (%l+)$")
    if source == "bank" or source == "cash" then
        return Bills.pay(exchange, player, draft, tonumber(job), tonumber(id), source)
    end
    if action:sub(1, 5) == "haul " then
        return require("games.linden.ownership.service").haul(exchange, player, action, draft)
    end
    if action:sub(1, 5) == "deal " then
        return require("games.linden.ownership.sale").accept(exchange, player, action, draft, commit)
    end
    if Actions.busy(player, uses[action:match("^%a+")]) then return "busy" end
    if action:sub(1,5) == "rent " then
        return require("games.linden.klint.rental.service").request(exchange.sim, player, action, draft, commit)
    end
    if action:sub(1, 5) == "home " then return exchange.tenancy:pay(player, action, draft) end
    if action:sub(1, 4) == "car " then
        return require("games.linden.ownership.service").buy(exchange, player, action, draft, commit)
    end
    if action:sub(1, 7) == "redeem " then
        return require("games.linden.ownership.service").redeem(exchange, player, action, draft)
    end
    if (action == "draw" or action:match("^quick ")) and Actions.handsBusy(player, true) then return "busy" end
    local handled = equipment(exchange, player, action)
    if handled then return handled end
    if verb == "give" then return transfer(exchange, player, draft, verb, number, amount) end
    return handle(exchange, player, draft, here, action, ground)
end

-- F picks up the bag in front without a look into the inventory. Its name alone says what to do.
local function lift(exchange, player, here, key)
    local status = "busy"
    if not Actions.handsBusy(player) then
        local draft = Record.copy(player.economy)
        status = Handling.lift(exchange, player, draft, here, key, "worn", 0)
    end
    exchange.send(player.id, "econ lift " .. status)
    keys(exchange, player)
end

-- "draw" stands for the key of the next weapon on the quick bar. Behind the last one it stays and empties the hand.
local function resolve(player, data)
    local revision = data:match("^(%d+) draw$")
    local key = revision and Combat.following(player)
    return key and revision .. " quick " .. key or data
end

-- A small burst allows opening the sheet and buying immediately, independent of chat and calls.
function Service.receive(exchange, player, data)
    local sim = exchange.sim
    if sim.players[player.id] ~= player or not player.created then return end
    data = resolve(player, data)
    local key = data:match("^%d+ quick ([1-8])$") or data:match("^%d+ draw$") and 0
    local prefix = key and "econ key " .. key .. " " or "econ "
    local credits = math.min(5, (player.tradeCredits or 5) + (sim.tick - (player.tradeTick or sim.tick)) / 12)
    if credits < 1 then
        if sim.tick >= (player.tradeNotice or 0) then
            exchange.send(player.id, prefix .. "busy")
            player.tradeNotice = sim.tick + 30
        end
        return
    end
    player.tradeCredits, player.tradeTick = credits - 1, sim.tick
    local here = Places.at(sim.world, player)
    local bag = data:match("^lift ([%w_%-]+)$")
    if bag then return lift(exchange, player, here, bag) end
    local status = request(exchange, player, here, data)
    if status == "dressed" then hang(exchange, player) end
    if data == "conway" or data:match("^%d+ rent ") then
        exchange.send(player.id, ("conway %d %d"):format(player.rental and player.rental.id or 0, clock.unix()))
    end
    Till.tell(exchange, player, here)
    exchange.send(player.id, prefix .. report(exchange, player, status, here))
end

-- Everybody gets the basic pay, and on top of it the wage for the time on duty. Keep both due if the basic pay does not fit
-- on the account any more or the profile cannot be written. What does not fit or what the city cannot pay stays due.
-- Businesses pay their own people right after that.
local function salary(exchange, player)
    local e = player.economy
    local room = Money.limit - e.bank - Money.salary
    local wage, relief = Payroll.share(exchange.accounts, player, room)
    if room < 0 then
        if e.online == Money.interval then exchange.send(player.id, "econ note limit") end
        return
    end
    local draft = Record.copy(e)
    draft.online, draft.bank = e.online - Money.interval, e.bank + wage - relief
    Flows.change(draft, "bank", Money.salary, "basic")
    Flows.change(draft, "bank", relief, "minimum")
    if wage > 0 and Payroll.settle(exchange.accounts, player, draft, wage, relief) or wage == 0 and commit(exchange.sim, player, draft) then
        exchange.send(player.id, ("econ salary %d %d"):format(Money.salary, wage))
        Wages.payday(exchange, player)
        keys(exchange, player)
    end
end

-- Count only simulated ticks of a connected, registered character, including partial seconds on rejoin. Time has stopped
-- for the dead, and it waits for somebody whose connection broke in the middle of a robbery.
function Service.step(exchange, player)
    if player.dead then return end
    local e = player.economy
    Gear.update(player)
    if player.absent then return end
    e.ticks = e.ticks + 1
    if e.ticks < 60 then return end
    e.ticks, e.online = 0, math.min(2147483647, e.online + 1)
    Payroll.second(exchange.accounts, player)
    local transition, cause
    if not (player.admin and player.admin.immortal) then
        if player.faint then player.faint.lying = player.faint.lying + 1 end
        if exchange.fates:expire(player) then return end
        transition, cause = Needs.second(e, function(note)
            exchange.send(player.id, "econ note " .. note)
        end)
    end
    if transition == "awake" then
        Wounds.wake(player)
        Recovery.awake(exchange, player)
        keys(exchange, player)
    elseif transition then
        Recovery.asleep(exchange, player, cause)
    end
    Wounds.heal(player)
    player.state.influence = Wounds.visible(player) or Influence.visible(e)
    if e.online >= Money.interval then salary(exchange, player) end
    return transition
end

Service.commit, Service.keys = commit, keys
return Service
