-- The workshop on the server: who may do what to which car, the log, its history and the search.
local Fixture = require("tests.economy.fixture")
local Rooms = require("games.linden.duty.rooms")
local Chassis = require("games.linden.vehicles.chassis")
local Tuning = require("games.linden.vehicles.tuning")
local Reach = require("games.linden.garage.reach")
local Logbook = require("games.linden.garage.logbook")
local Game = require("games.linden")
local f = Fixture.new()
local sim, world = f.sim, f.sim.world
local fleet, shop = world.vehicles, sim.service.garage
local mechanic, inbox = f:join(1, "Tara")
local customer = f:join(2, "Emil")

local function send(player, message)
    f.inbox[player.id].garage.reply = nil
    f:send(player, message)
    local reply = f.inbox[player.id].garage.reply
    return reply and (reply.done or reply.reason)
end
local reasons = require("games.linden.garage.inbox").reasons
local function refused(player, message, reason) assert(send(player, message) == reasons[reason], message) end

-- The shift begins in the office of Tiefgang 12. It changes no clothes.
world.roster.list = {["Tara:0"] = world.jobs.ranks[13], ["Emil:0"] = world.jobs.ranks[2]}
for _, player in ipairs({mechanic, customer}) do world.roster:check(player) end
local look = mechanic.state.look
assert(not Game.action(world, mechanic, sim.players, "duty"))
local room = Rooms.center(3)
assert(not world:blocked(room.x, room.z, Game.radius) and Rooms.at(room) == 3)
for _, p in ipairs({mechanic, customer}) do p.x, p.z, p.state.floor = room.x, room.z, room.floor end
assert(not Game.action(world, customer, sim.players, "duty"), "The police has no locker here")
assert(Game.action(world, mechanic, sim.players, "duty") and mechanic.state.duty == 11)
assert(not Game.state.decode(Game.state.encode(mechanic.state)).duty and mechanic.state.look == look)
local Save = require("games.linden.character.save")
local saved = assert(Save.encode(mechanic))
mechanic.state.duty = nil
assert(Save.encode(mechanic) == saved, "A plain-clothes shift must stay readable by the previous server")
world.roster:check(mechanic)
assert(mechanic.state.duty == 11)
local again = Game.spawn(9, "Tara")
assert(Save.restore(world, again, {}, saved, Game.radius) and again.state.duty == 11)
assert(Game.characters.equip(mechanic, look), "Mechanics may change their own clothes")
sim.service.records.units:update()
assert(not mechanic.unit and not inbox.files.units, "The files belong to the police and the clinic")
shop:update()
assert(inbox.garage.role == "tuner" and not inbox.garage.reads and not f.inbox[2].garage.role)

-- Only next to a standing car, only on duty, and never over the work of somebody else.
local car = fleet.list[21]
local function beside(player, side) player.x, player.z = Chassis.point(car, side * (car.spec.halfWidth + 0.6), 0) end
local function code(look)
    local fit = Tuning.decode(car.spec, car.code)
    for key, value in pairs(look) do fit[key] = value end
    return Tuning.encode(fit)
end
local sport = code({motor = 2, paint = 24, power = 35, height = -20})
local order = ("garage fit 21 %s %s"):format(Tuning.stock, sport)
refused(mechanic, order, "far")
beside(mechanic, -1)
beside(customer, 1)
assert(Reach.near(world, mechanic, car) and Reach.list(world, mechanic)[1])
refused(customer, order, "rights")
car.speed = 2
refused(mechanic, order, "busy")
car.speed = 0
refused(mechanic, "garage fit 21 " .. sport .. " " .. Tuning.stock, "changed")
refused(mechanic, "garage fit 21 " .. Tuning.stock .. " " .. Tuning.stock, "invalid")
refused(mechanic, "garage fit 21 " .. Tuning.stock .. " ______", "invalid")
refused(mechanic, "garage fit 21", "invalid")
refused(mechanic, "garage fit 999 " .. Tuning.stock .. " " .. sport, "far")
assert(car.code == Tuning.stock and #shop.logbook.list == 0, "A refused request leaves no trace")
assert(fleet:use(customer, sim.players) and car.driver == customer.id)
assert(send(mechanic, order) == "fit" and car.code == sport and mechanic.economy.cash == customer.economy.cash)

-- The fit belongs to the car. Another driver finds it, and nobody brings an old one along.
customer.economy.garage = {[car.kind] = "100000"}
assert(fleet:use(customer, sim.players) and fleet:use(customer, sim.players) and car.code == sport)

refused(mechanic, "garage fuel 21 101", "invalid")
refused(mechanic, "garage fuel 21 100", "same")
refused(mechanic, "garage repair 21", "same")
assert(send(mechanic, "garage fuel 21 5") == "fuel" and car.energy == 0.05)
car.damage, car.dents, car.doors = 0.4, 77, 1
assert(send(mechanic, "garage repair 21") == "repair" and car.damage == 0 and car.dents == 0 and car.doors == 0)

-- The history of a car is for everybody who works on it, the whole log for the upper grades and the server team.
send(mechanic, "garage car 21 999999999")
local log = inbox.garage.answers["car 21 999999999"]
assert(#log.rows == 3 and not log.more and log.rows[1].action == "repair" and log.rows[1].before == "40")
local first = log.rows[3]
assert(first.name == "Tara West" and first.account == "" and shop.logbook.list[1].account == "Tara" and first.role == "tuner" and first.driver == "Emil West")
assert(first.before == Tuning.stock and first.after == sport and math.abs(first.at - clock.unix()) < 5)
refused(mechanic, "garage all 999999999", "rights")
world.roster.list["Tara:0"] = world.jobs.ranks[14]
world.roster:check(mechanic)
shop:update()
assert(inbox.garage.reads)
local plate = require("games.linden.vehicles.registration").of
local function search(text)
    local place = "all 999999999" .. text
    send(mechanic, "garage " .. place)
    return #inbox.garage.answers[place].rows
end
assert(search("") == 3 and search(" emil") == 3 and search(" " .. plate(21):lower()) == 3 and search(" " .. plate(22)) == 0 and search(" TARA") == 3)

-- What the tablet writes about an entry.
local Rows = require("games.linden.devices.tuning.rows")
local text = {}
for _, change in ipairs(Rows.changes(first)) do text[#text + 1] = table.concat(change, "|") end
text = table.concat(text, "\n")
assert(text:find("Motor|Serie|Rennsport", 1, true) and text:find("Leistung|+0 %|+35 %", 1, true)
    and text:find("Bodenfreiheit|+0 mm|-20 mm", 1, true) and #Rows.changes(first) == 4, text)

-- Pages follow each other without a gap, and the longest entries still fit one message.
for i = 1, 120 do
    shop.logbook:add({name = "Zoe", account = "Zoe", role = "admin", car = 3, kind = 1, driver = "", action = "fuel", before = "1", after = tostring(i % 100)})
end
local seen, before = {}, 999999999
repeat
    local place = ("all %d zoe"):format(before)
    send(mechanic, "garage " .. place)
    log = inbox.garage.answers[place]
    for _, entry in ipairs(log.rows) do
        assert(not seen[entry.id])
        seen[entry.id], before = true, entry.id
    end
until not log.more
local count = 0
for _ in pairs(seen) do count = count + 1 end
assert(count == 120)
local long = ("Ö"):rep(32)
for _ = 1, Logbook.size do
    shop.logbook:add({name = long, account = ("a"):rep(16), role = "tuner", car = 21, kind = 10, driver = long, action = "fit", before = sport, after = sport})
end
send(mechanic, "garage car 21 999999999")
log = inbox.garage.answers["car 21 999999999"]
assert(#log.rows == Logbook.size and log.more and #f.sent[#f.sent - 1][2] < 15000)

-- The server team needs no shift. Without either, a request that is already on its way changes nothing.
mechanic.state.duty = nil
refused(mechanic, "garage fuel 21 50", "rights")
shop:update()
assert(not inbox.garage.role)
mechanic.admin = {}
assert(send(mechanic, "garage fuel 21 50") == "fuel" and shop.logbook.list[#shop.logbook.list].role == "admin")
mechanic.admin = nil
sim.open = true
assert(send(mechanic, "garage fuel 21 60") == "fuel" and shop.logbook.list[#shop.logbook.list].role == "local")

-- The list of the log ends at its limit.
local most = Logbook.most
Logbook.most = #shop.logbook.list
shop.logbook:add({name = "Zoe", account = "Zoe", role = "admin", car = 3, kind = 1, driver = "", action = "fuel", before = "1", after = "2"})
assert(#shop.logbook.list == Logbook.most)
Logbook.most = most
print("PASS tuning shop | shift, rights, reach, conflict, fuel, repair, history, search, pages and limits")
