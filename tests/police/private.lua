-- Private cars on the street: the menu has them towed to Hookline Recovery for a reason, never to the yard of the police.
local Condition = require("games.linden.replication.condition")
local Impound = require("games.linden.ownership.impound")
local Registration = require("games.linden.vehicles.registration")
local Road = require("games.linden.ownership.road")
local Roster = require("games.linden.jobs.roster")
local Scene = require("tests.police.scene")
local Tuning = require("games.linden.vehicles.tuning")
local Wire = require("games.linden.records.wire")
local s = Scene.new()
local world, f, chief, officer, ben = s.sim.world, s.f, s.chief, s.officer, s.ben
local field = Scene.field

local function register(query)
    f.sent = {}
    f:send(chief, "file cars " .. query)
    local lines = Wire.split(f.sent[#f.sent][2], "\n")
    assert(lines[1] == "file cars")
    return lines
end

local deed = world.deeds:issue(Roster.figure(ben), 2, Tuning.stock, Condition.new, "osttor")
local parked = world.deeds:issue(Roster.figure(ben), 5, Tuning.stock, Condition.new, "osttor")
local pose = {x = field.x, z = field.z, yaw = 0, y = world:height(field.x, field.z)}
Road.bring(world, deed, {id = assert(require("games.linden.admin.fleet").available(world.vehicles, nil, 2)), pose = pose})
local car, order = deed.car, "tow verkehr 1 " .. deed.plate

-- The register names the owner of every private car once, no matter whether it is on the road.
for _, entry in ipairs({deed, parked}) do
    local lines = register(entry.plate:lower())
    assert(#lines == 3 and lines[3]:match("^" .. entry.plate .. "\t0\t" .. ben.number .. "\towner\t\t"))
end

-- The order needs a reason and the plate of this very car, and the right to tow.
s:put(officer, car.x + 2.2, car.z)
s:refused(officer, order, "rights")
s:put(officer, 300, 80)
s:put(chief, car.x + 2.2, car.z)
s:refused(chief, "tow", "invalid")
s:refused(chief, "tow laune 0 " .. deed.plate, "invalid")
s:refused(chief, "tow verkehr 0 " .. parked.plate, "invalid")
s:accepted(chief, order)
s:run(3)
assert(deed.car)
f.sent = {}
s:run(3.2)
assert(s:answer(chief, "towed")[1] == "towed " .. deed.plate .. "\tHookline Recovery" and s:answer(chief, "done"))
assert(f.inbox[chief.id].police:current() == deed.plate .. " steht jetzt hier: Hookline Recovery")
assert(not deed.car and not car.impound and deed.impound.reason == "verkehr" and deed.impound.locked)
assert(f.inbox[ben.id].alert.title == "Abgeschleppt")
assert(register("")[3]:match("^" .. deed.plate .. "\t0\t" .. ben.number .. "\towner\tHookline Recovery\t"))

-- It stays locked while nobody is on duty. Then the police gives it free and the owner pays.
Scene.shift(chief)
Scene.shift(officer)
s:run(60)
ben.economy.bank = 50000
s:put(ben, Impound.x, Impound.z)
f:action(ben, "redeem 12000 " .. deed.plate, "locked")
Scene.shift(chief, 5)
s:run(0.6)
f:send(chief, "file free " .. deed.plate)
f:action(ben, "redeem 12000 " .. deed.plate, "paid")
assert(deed.car and ben.economy.bank == 38000)

-- Six towed cars of the city fill the yard of the police, and the private cars still have all of their bays.
local towed = 0
for id = 20, 60 do
    local other = world.vehicles.list[id]
    if other and not other.plate and other.z > 10000 and s.police.impound:tow(other, "Mira") then towed = towed + 1 end
end
assert(towed == 6)
for i = 2, #Impound.bays do assert(require("games.linden.admin.fleet").clear(world, 6, Impound.bays[i]), i) end

-- Somebody in cuffs gets no car.
Road.store(world, deed, Impound.id)
ben.state.cuffs = 1
f:send(ben, "cars fetch " .. deed.plate)
assert(not deed.car and f.inbox[ben.id].cars.reply.reason == f.inbox[ben.id].cars.reasons.cuffed)
ben.state.cuffs = nil
assert(Registration.valid(deed.plate))
s:close()
