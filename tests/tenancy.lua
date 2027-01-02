-- Renting a flat in Klint, from the front door to the end of the contract: money, lock, keys, bell and cupboard.
local Fixture = require("tests.economy.fixture")
local Access = require("games.linden.klint.homes.access")
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Cupboard = require("games.linden.tenancy.cupboard")
local Doors = require("games.linden.doors")
local Game = require("games.linden")
local Handle = require("games.linden.handle")
local Inbox = require("games.linden.social.inbox")
local Leases = require("games.linden.klint.homes.leases")
local Levels = require("games.linden.levels")
local Record = require("games.linden.economy.record")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local rent = require("games.linden.tenancy.rent").quote
local radius = Game.radius
Stock.all()

-- Every test sees the time it asks for.
local real, ahead = clock.unix, 0
clock.unix = function() return real() + ahead end
local hour, day = 3600, 86400

local game = Fixture.new()
local sim, world = game.sim, game.sim.world
local service = sim.service.tenancy
local anna, annas = game:join(1, "Anna")
local ben, bens = game:join(2, "Ben")
local carla, carlas = game:join(3, "Carla")

local function stand(player, x, z, floor)
    player.x, player.z, player.state.floor, player.state.activity = x, z, floor or 0, nil
    sim.interest:update(player)
    world.occupants:update(player)
end

local function entrance(unit)
    for _, door in ipairs(Storeys.get(world.objects, unit.building, unit.level).doors) do
        if door.unit == unit and door.closer then return door end
    end
end

-- Outside of a flat door, or inside with a negative distance.
local function at(player, door, distance, along)
    local side = (door.swing > 0 and -1 or 1) * (distance or 1)
    stand(player, door.x + side*door.sin + (along or 0)*door.cos, door.z + side*door.cos - (along or 0)*door.sin, door.floor)
end

local function pass(seconds)
    for _ = 1, math.ceil(seconds * 20) do Doors.step(world, sim.players, 0.05, radius) end
end

local function use(player)
    return Game.action(world, player, sim.players, "use")
end

local function lock(player)
    return Game.action(world, player, sim.players, "lock")
end

local function wait(seconds)
    for _ = 1, seconds * 2 do
        sim.tick = sim.tick + 30
        service:update()
    end
end

local function ask(player, message, reason)
    local inbox = game.inbox[player.id]
    inbox.homes.reply = nil
    game:send(player, message)
    local reply = assert(inbox.homes.reply, message)
    assert(reply.reason == (reason and inbox.homes.reasons[reason]), message .. ": " .. tostring(reply.reason))
end

-- The only contract of a phone.
local function own(inbox)
    local list = inbox.homes:contracts()
    assert(#list <= 1)
    return list[1]
end

-- Every flat has a price in whole five euros.
local cheapest, dearest = math.huge, 0
for _, unit in pairs(Stock.units) do
    local cents = rent(unit)
    assert(cents % 500 == 0 and cents > 0, unit.id)
    cheapest, dearest = math.min(cheapest, cents), math.max(dearest, cents)
end
print(("rent %d to %d euros"):format(cheapest / 100, dearest / 100))

local flat, other
for _, b in ipairs(Stock.all()) do
    for i, unit in ipairs(b.units) do
        if not flat and b.units[i + 1] and unit.level > 0 and b.units[i + 1].level == unit.level and unit.category == "mittel" then
            flat, other = unit, b.units[i + 1]
        end
    end
end
local door, price = entrance(flat), rent(flat)
local order = ("home %d rent %s"):format(price, flat.id)

-- No money leaves the account unless the contract is safe.
anna.economy.bank, ben.economy.bank = price * 10, price * 10
game:action(anna, order, "far")
at(anna, door)
assert(Access.flat(world, anna) == flat and not Spot.inside(anna))
game:action(anna, ("home %d rent %s"):format(rent(other), other.id), "far")
game:action(anna, ("home %d rent %s"):format(price - 1, flat.id), "changed")
game:action(anna, "home 1 rent nowhere/1", "invalid")
game:action(anna, "home 1 buy " .. flat.id, "invalid")
game:action(anna, ("home %d extend %s"):format(price, flat.id), "over")
anna.economy.bank = price - 1
game:action(anna, order, "funds")
anna.economy.bank = price * 10
game.store.failed = true
game:action(anna, order, "error")
game.store.failed = nil
service.leases.database = {failed = true, write = function() end}
game:action(anna, order, "error")
service.leases.database = nil
assert(anna.economy.bank == price * 10 and not next(world.leases.units) and not own(annas))

-- A free flat is open to everybody, so a visitor looks around before signing.
assert(use(anna) and world.open[door.id])
at(anna, door, -1.3)
pass(3)
assert(Access.flat(world, anna) == flat and Spot.inside(anna) == flat)

-- Of two people who agree at the same moment one pays and gets the flat.
at(ben, door)
local revision = ben.economy.revision
game:action(anna, "view", "ready")
require("games.linden.economy.ledger").expect(annas, anna.economy.revision .. " " .. order)
game:action(anna, order, "paid")
game:action(ben, order, "taken", revision)
assert(anna.economy.bank == price * 9 and ben.economy.bank == price * 10)
assert(annas.ledger[1].text == "Miete" and annas.ledger[1].amount == -price)
assert(own(annas).unit == flat and not own(bens) and bens.homes.city[flat.id] == "locked")
assert(annas.homes.left(own(annas)) == "30 Tage" or annas.homes.left(own(annas)) == "29 Tage")

-- The same request again does not pay twice, and nobody pays further ahead than one term.
at(anna, door)
game:action(anna, order, "taken")
local extend = ("home %d extend %s"):format(price, flat.id)
game:action(anna, extend, "paid")
game:action(anna, extend, "early")
assert(anna.economy.bank == price * 8)
local lease = world.leases.units[flat.id]
lease.ends = lease.ends - Leases.term

-- Only the key opens a locked door from outside. From inside it opens to everybody.
world.open[door.id] = nil
pass(3)
stand(anna, 0, 0)
at(ben, door)
assert(not use(ben) and not world.open[door.id])
assert(Spot.inside(ben) == nil)
at(ben, door, -1.3)
assert(use(ben) and world.open[door.id], "Somebody is locked in")
at(ben, door)
pass(4)
at(ben, door, 5)
pass(4)
assert(not world.open[door.id])
at(anna, door)
assert(use(anna) and world.open[door.id])
at(anna, door, 5)
pass(4)

-- Whoever has a key turns it, nobody else does.
at(ben, door)
at(anna, door)
assert(not lock(ben) and lease.locked)
assert(lock(anna) and not lease.locked and bens.homes.city[flat.id] == "open")
at(anna, door, 6)
assert(use(ben) and world.open[door.id], "An unlocked flat stays shut")
at(ben, door, 5)
pass(4)
at(anna, door)
assert(lock(anna) and lease.locked)

-- Keys change hands in person between contacts.
local number = ben.phone.number
ask(anna, "homes lend " .. flat.id .. " " .. number, "contact")
at(ben, door, 1, .7)
at(anna, door, 1, -.3)
game:send(anna, "offer 2")
game:send(ben, "agree " .. anna.phone.number)
at(ben, door, 9)
ask(anna, "homes lend " .. flat.id .. " " .. number, "near")
at(ben, door, 1, .7)
ask(ben, "homes lend " .. flat.id .. " " .. anna.phone.number, "over")
ask(anna, "homes lend " .. flat.id .. " " .. number)
assert(bens.homes.keys[flat.id] and not own(bens) and not bens.homes.keys[flat.id].ends)
assert(own(annas).holders[1] == number and bens.alert.app == "homes")
-- What a restart would forget is refused while the database is away. Locking goes on.
world.leases.database = {failed = true, write = function() end}
ask(anna, "homes recall " .. flat.id .. " " .. number, "offline")
ask(anna, "homes lend " .. flat.id .. " " .. number, "offline")
ask(anna, "homes quit " .. flat.id, "offline")
assert(lease.keys["Ben:0"] and world.leases.units[flat.id] == lease)
at(ben, door)
assert(lock(ben) and not lease.locked and lock(ben) and lease.locked)
world.leases.database = nil
at(anna, door, 9)
at(ben, door)
assert(lock(ben) and not lease.locked and lock(ben) and lease.locked)
at(ben, door)
assert(use(ben) and world.open[door.id])
at(ben, door, 9)
pass(4)
ask(anna, "homes recall " .. flat.id .. " " .. number)
ask(anna, "homes recall " .. flat.id .. " " .. number, "gone")
assert(not bens.homes.keys[flat.id] and #own(annas).holders == 0)
at(ben, door)
assert(not use(ben) and not lock(ben))
wait(40)

-- A contract has a limited number of keys.
for i = 1, Leases.most do world.leases:grant(lease, "Gast" .. i .. ":0") end
at(anna, door, 1, -.5)
at(ben, door, 1, .6)
ask(anna, "homes lend " .. flat.id .. " " .. number, "keys")
for i = 1, Leases.most do world.leases:revoke(lease, "Gast" .. i .. ":0") end

-- The bell reaches whoever has a key, anywhere. A visitor who is let in enters once.
stand(anna, 0, 0)
at(ben, door)
bens.alert = nil
assert(not use(ben) and bens.alert.title == "Du hast geklingelt" and #annas.homes.rings == 1)
assert(annas.homes.rings[1].name == anna.phone.contacts[number].name and annas.homes:badge() == 1)
use(ben)
assert(#annas.homes.rings == 1, "The bell rings twice")
ask(carla, "homes admit " .. annas.homes.rings[1].ticket, "gone")
local ticket = annas.homes.rings[1].ticket
ask(anna, "homes decline " .. ticket)
assert(#annas.homes.rings == 0 and bens.alert.title == "Gerade kein Besuch" and not world.open[door.id])
ask(anna, "homes admit " .. ticket, "gone")
wait(11)
use(ben)
ask(anna, "homes admit " .. annas.homes.rings[1].ticket)
assert(world.open[door.id] and bens.alert.title == "Die Tür ist offen" and #annas.homes.rings == 0)
pass(1)
at(ben, door, -2.5)
pass(4)
at(ben, door, -1.3)
assert(not world.open[door.id] and use(ben) and world.open[door.id])
at(ben, door, 5)
pass(4)
wait(46)
at(ben, door)
assert(not use(ben), "A visitor comes back without ringing")
assert(#annas.homes.rings == 1)
wait(31)
assert(#annas.homes.rings == 0 and bens.alert.title == "Niemand öffnet")
use(ben)
at(ben, door, 9)
wait(1)
assert(#annas.homes.rings == 0, "Nobody is at the door any more")
-- Without a contact the name stays hidden.
at(carla, door)
use(carla)
assert(annas.homes.rings[1].name == "Unbekannt")
service:leave(carla)
assert(#annas.homes.rings == 0)
at(carla, door, 9)

-- The cupboard opens to the tenant and everybody with a key, and nobody takes the same thing twice.
local function front(unit)
    for floor = 0, unit.building.top do
        if unit.building.plans[floor] then
            for _, item in ipairs(Storeys.get(world.objects, unit.building, floor).items) do
                local probe = {x = 0, z = 0, state = {floor = floor}}
                if item.unit == unit then
                    local bounds = item.shape.bounds
                    local u, v = bounds.x, bounds.z + bounds.d/2 + .45
                    probe.x, probe.z = item.x + item.c*u + item.s*v, item.z - item.s*u + item.c*v
                    if Cupboard.near(world, probe) == unit then return probe.x, probe.z, floor end
                end
            end
        end
    end
end
local cx, cz, cf = front(flat)
local function stock(player, id)
    local draft = Record.copy(player.economy)
    assert(not Bags.stow(draft.pocket, Bags.article(id)))
    player.economy = draft
end
stock(anna, "salve")
local function slotOf(bag, id)
    for slot, thing in pairs(bag.slots) do if thing.id == id then return slot end end
end
stand(anna, cx, cz, cf)
stand(ben, cx, cz, cf)
game:action(ben, "view cupboard-1", "gone")
assert(not bens.economy.state.ground)
local state = game:action(anna, "view cupboard-1", "ready")
local key = state.ground.key
assert(state.ground.id == "cupboard" and key ~= "cupboard-1")
local function full(state) return state.revision .. "." .. state.groundRevision end
local slot = slotOf(anna.economy.pocket, "salve")
game.store.failed = true
game:action(anna, ("drop pocket %d %s 0"):format(slot, key), "error", full(state))
game.store.failed = nil
assert(slotOf(anna.economy.pocket, "salve"))
state = game:action(anna, ("drop pocket %d %s 0"):format(slot, key), "moved", full(state))
assert(not slotOf(anna.economy.pocket, "salve") and slotOf(state.ground, "salve"))
world.leases:grant(lease, "Ben:0")
local seen = game:action(ben, "view cupboard-1", "ready")
local take = ("drop %s %d pocket 0"):format(key, slotOf(state.ground, "salve"))
local annasView, bensView = full(state), full(seen)
game:action(ben, take, "moved", bensView)
game:action(anna, take, "changed", annasView)
assert(slotOf(ben.economy.pocket, "salve") and not slotOf(anna.economy.pocket, "salve"))
state = game:action(ben, "view cupboard-1", "ready")
game:action(ben, ("drop pocket %d %s 0"):format(slotOf(ben.economy.pocket, "salve"), key), "moved", full(state))
game:action(ben, "lift " .. key .. " worn 0", "gone")

-- A weapon keeps its number in the cupboard, even if the figure that put it there starts over.
local arms = sim.service.police.firearms
stock(ben, "pistol")
state = game:action(ben, "view cupboard-1", "ready")
game:action(ben, ("drop pocket %d %s 0"):format(slotOf(ben.economy.pocket, "pistol"), key), "moved", full(state))
local weapon = arms.list[#arms.list]
assert(weapon.bag == key and weapon.owner == ben.number)
sim.service.police:purge(ben.number)
state = game:action(anna, "view cupboard-1", "ready")
game:action(anna, ("drop %s %d pocket 0"):format(key, slotOf(state.ground, "pistol")), "moved", full(state))
assert(#arms:of(anna.number) == 1 and arms:of(anna.number)[1].serial == weapon.serial)
local unarmed = Record.copy(anna.economy)
unarmed.pocket.slots[slotOf(unarmed.pocket, "pistol")] = nil
anna.economy = unarmed
world.leases:revoke(lease, "Ben:0")
state = game:action(ben, "view", "ready")
game:action(ben, "view " .. key, "gone")
stock(anna, "pistol")
state = game:action(anna, "view cupboard-1", "ready")
game:action(anna, ("drop pocket %d %s 0"):format(slotOf(anna.economy.pocket, "pistol"), key), "moved", full(state))
weapon = arms.list[#arms.list]
assert(weapon.bag == key and weapon.owner == anna.number)

-- A contract that runs out warns three times and never takes money by itself.
local bank = anna.economy.bank
for _, left in ipairs({71, 23, .5}) do
    annas.alert, lease.ends = nil, clock.unix() + left*hour
    wait(1)
    assert(annas.alert and annas.alert.title == "Miete läuft ab", left)
    annas.alert = nil
    wait(5)
    assert(not annas.alert, "The same warning twice")
end
assert(annas.homes:badge() == 1 or own(annas).ends)
game:action(anna, extend, "paid")
assert(lease.ends > clock.unix() + 30*day and anna.economy.bank == bank - price)

-- At the own door F locks, unless somebody there needs help.
local around = {me = anna, world = world, inbox = annas, players = {[1] = anna, [2] = ben}}
at(anna, door)
at(ben, door, 1, 0.6)
assert(Handle.at(around) == "lock")
ben.state.ragdoll = true
assert(Handle.at(around) == "aid")
ben.state.ragdoll = nil

-- A reset figure gets a new inbox after the server told everything about its flat.
annas.homes.rings = {{ticket = "0", id = flat.id, name = "Ben"}}
local fresh = Inbox.new()
fresh:inherit(annas)
assert(own(fresh).unit == flat and fresh.homes.city[flat.id] and #fresh.homes.rings == 0 and not fresh.homes.reply)

-- After the end the flat is free, nobody inside is locked in, and the things wait at the City Hall.
ahead = 31*day
local function counter(player) stand(player, Cupboard.counter.x, Cupboard.counter.z + 1.4) end
counter(anna)
game:action(anna, "view cupboard-1", "gone")
at(ben, door, -1.3)
wait(1)
assert(not world.leases.units[flat.id] and not own(annas) and annas.homes.waiting[1].key == key)
assert(annas.alert.title == "Mietvertrag abgelaufen" and not carlas.homes.city[flat.id])
assert(Access.allowed(world, ben, door) and anna.economy.bank == bank - price)
state = game:action(anna, "view cupboard-1", "ready")
assert(state.ground.key == key and slotOf(state.ground, "salve"))
stock(anna, "antibiotic")
state = game:action(anna, "view cupboard-1", "ready")
game:action(anna, ("drop pocket %d %s 0"):format(slotOf(anna.economy.pocket, "antibiotic"), key), "counter", full(state))
game:action(anna, ("drop pocket %d %s %d"):format(slotOf(anna.economy.pocket, "antibiotic"), key, slotOf(state.ground, "salve")),
    "counter", full(state))
-- Two pistols look the same, but only the register tells them apart. So they cannot change places here either.
stock(anna, "pistol")
state = game:action(anna, "view cupboard-1", "ready")
local mine, theirs = slotOf(anna.economy.pocket, "pistol"), slotOf(state.ground, "pistol")
local other = arms:of(anna.number)[1]
assert(other.serial ~= weapon.serial)
game:action(anna, ("drop pocket %d %s %d"):format(mine, key, theirs), "counter", full(state))
game:action(anna, ("drop %s %d pocket %d"):format(key, theirs, mine), "counter", full(state))
assert(weapon.bag == key and arms:of(anna.number)[1] == other and #arms:of(anna.number) == 1)
unarmed = Record.copy(anna.economy)
unarmed.pocket.slots[mine] = nil
anna.economy = unarmed
state = game:action(anna, "view cupboard-1", "ready")
game:action(anna, ("drop %s %d pocket 0"):format(key, theirs), "moved", full(state))
assert(weapon.bag == "" and arms:of(anna.number)[1] == weapon)
state = game:action(anna, "view cupboard-1", "ready")
counter(ben)
game:action(ben, "view cupboard-1", "gone")
game:action(anna, ("drop %s %d pocket 0"):format(key, slotOf(state.ground, "salve")), "moved", full(state))
assert(slotOf(anna.economy.pocket, "salve") and not annas.homes.waiting[1])
game:action(anna, "view cupboard-1", "gone")

-- Whoever logs out in a flat that somebody else rents afterwards comes back in front of its door.
at(ben, door)
game:action(ben, order, "paid")
local function away(player, distance)
    at(player, door, -distance)
    service:join(player)
end
away(ben, 1.3)
assert(Spot.inside(ben) == flat, "The tenant had to leave")
away(carla, 1.3)
assert(not Spot.inside(carla) and carla.state.floor == flat.level and Access.flat(world, carla) == flat)
at(carla, door, 30)

-- Moving out early frees the flat and everybody hears it.
ask(ben, "homes quit " .. flat.id)
ask(ben, "homes quit " .. flat.id, "over")
assert(not world.leases.units[flat.id] and not own(bens) and not annas.homes.city[flat.id])

-- A new figure keeps the contract of its account and the keys it gave away, but no borrowed ones.
lease = world.leases:sign("Ben:0", flat, clock.unix())
world.leases:grant(lease, "Anna:0")
world.leases:inherit("Ben:0", "Ben:1")
world.leases:inherit("Anna:0", "Anna:1")
assert(world.leases:of("Ben:1", flat.id) == lease and not world.leases:of("Ben:0", flat.id) and not next(lease.keys))
world.leases:finish(lease)
world.leases:forget(lease)

-- Damaged requests change nothing.
for _, text in ipairs({"homes", "homes lend", "homes lend x", "homes admit 99999999999999999999", "homes steal 1", "homes quit now"}) do
    game:send(anna, text)
end

-- An unreadable file stays closed and is never overwritten. The next start reads what the last one wrote.
local Cupboards = require("games.linden.tenancy.cupboards")
local Keys = require("games.linden.economy.keys")
assert(game.store:read("&Anna") == "cupboards 1\n", "Empty cupboards take room")
local function read(data, void)
    game.store:write("&Anna", data)
    return Cupboards.new(sim.profiles, world.leases, world.objects, void)
end
local shelf = {id = "cupboard", key = Keys.next(), slots = {Bags.article("salve")}}
local line = flat.id .. " bed1 " .. Codec.encode(shelf) .. "\n"
assert(read("cupboards 1\n" .. line):of("Anna", flat.id, "bed1").bag.key == shelf.key)
for _, broken in ipairs({"cupboard 1\n", "cupboards 1\nbroken", "cupboards 1\n" .. line .. line, "cupboards 1\n" .. line:sub(1, -2),
                         "cupboards 1\n" .. flat.id .. " bed1 broken\n"}) do
    local again = read(broken)
    assert(not again:of("Anna", flat.id, "bed1") and #again:waiting("Anna") == 0 and game.store:read("&Anna") == broken)
end
-- A parcel waits in the cupboard as long as its order runs.
local parcel, running = Bags.new("parcel"), true
local again = read("cupboards 1\n", function(name) return name ~= parcel.key or not running end)
local entry = again:of("Anna", flat.id, "bed1")
entry.bag.slots[1] = parcel
assert(again:waiting("Anna")[1] == entry and entry.bag.slots[1] == parcel)
local before = entry.revision
running = false
assert(#again:waiting("Anna") == 0 and not entry.bag.slots[1] and entry.revision == before + 1)
-- The cupboard is never a thing inside of another container.
assert(not Codec.fill("locker", "0100(abc,)") and not Codec.decode("00(a,0100(b,))"))
clock.unix = real
