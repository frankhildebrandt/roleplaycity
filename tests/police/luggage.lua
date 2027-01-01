-- Hands, holster, worn and nested bags in the hands of the police: search, seizure, return, the register and the rule for
-- cuffed hands.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Scene = require("tests.police.scene")
local s = Scene.new()
local sim, f, officer, chief, ben, ida = s.sim, s.f, s.officer, s.chief, s.ben, s.ida
local police, ground = s.police, sim.service.ground

local function file(player, message)
    f.sent = {}
    f:send(player, "file " .. message)
    for _, entry in ipairs(f.sent) do
        if entry[1] == player.id and entry[2]:match("^file refused\n") then return entry[2]:sub(14) end
    end
end

local function outfit(e)
    e.pocket, e.worn = Kit.fill("pocket", {water = 2}), Bags.new("worn")
    Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
    local pack = Kit.pack(e, {apple = 3})
    assert(not Bags.stow(pack, Kit.fill("briefcase", {pistol = 1, haze = 6})))
    Kit.wear(e, "left", Kit.fill("suitcase", {knife = 1, pistol = 1}))
    Kit.wear(e, "right", Bags.article("bat"))
end

local function inventory(player)
    return Codec.content(player.economy.pocket) .. "." .. Codec.content(player.economy.worn)
end

local function found(message)
    s:accepted(officer, message)
    return table.concat(s:answer(officer, "bags"), "\n")
end

-- Everything on the person shows with its place and its number, down to the innermost bag, but not the locker.
s:face(officer, ben)
s:change(ben, function(e)
    outfit(e)
    e.locker = Kit.fill("locker", {pistol = 1, crowbar = 1})
end)
s:accepted(officer, "cuff " .. ben.id .. " 2")
assert(Kit.worn(ben.economy, "right") == nil and Kit.worn(ben.economy, "left").id == "suitcase")
local list = found("search " .. ben.id)
local numbers = {}
for _, entry in ipairs(police.firearms:of(ben.number)) do numbers[#numbers + 1] = entry.serial end
assert(#numbers == 4)
for _, row in ipairs({"pocket\twater\t2\t\tpocket\t0", "holster\t1\t\thip\t0", "pistol\t1\tTV%-%d+\tholster\t1", "pack\t1\t\tback\t0",
    "briefcase\t1\t\tpack\t1", "pistol\t1\tTV%-%d+\tbriefcase\t2", "haze\t6\t\tbriefcase\t2", "suitcase\t1\t\thand\t0",
    "knife\t1\t\tsuitcase\t1", "bat\t1\t\tpocket\t0"}) do assert(list:find(row), row) end
assert(not list:find("crowbar") and select(2, list:gsub("TV%-", "")) == 3)

-- A bag leaves with everything inside and comes back unchanged. The numbers go with it.
local before, suitcase = inventory(ben), Codec.encode(Kit.worn(ben.economy, "left"))
local key = Kit.worn(ben.economy, "left").key
s:refused(officer, "seize " .. ben.id .. " nothing", "gone")
s:refused(officer, "seize " .. ben.id .. " pocket", "gone")
s:refused(officer, "seize " .. ben.id .. " worn", "gone")
s:refused(officer, "seize " .. ben.id .. " locker pistol", "gone")
f.store.failed = true
s:refused(officer, "seize " .. ben.id .. " " .. key, "error")
f.store.failed = nil
assert(inventory(ben) == before and #police.exhibits.list == 0 and #police.firearms:of(ben.number) == 4)
s:accepted(officer, "seize " .. ben.id .. " " .. key)
local exhibit = police.exhibits.list[1]
assert(#police.exhibits.list == 1 and exhibit.kind == "bag" and exhibit.content == suitcase and exhibit.person == ben.number)
assert(police.firearms.bySerial[exhibit.serial].state == 3 and #police.firearms:of(ben.number) == 3)
assert(require("games.linden.police.exhibits").title(exhibit) == "Koffer mit Arbeitsmesser, Pistole")
assert(not Kit.worn(ben.economy, "left") and f.inbox[ben.id].economy.state.revision == ben.economy.revision)
s:refused(officer, "seize " .. ben.id .. " " .. key, "gone")
f.store.failed = true
assert(file(officer, "giveback 1") == "error" and #police.exhibits.list == 1 and not Kit.worn(ben.economy, "left"))
f.store.failed = nil
police.exhibits.database = {failed = true, write = function() end}
assert(file(officer, "giveback 1") == "error" and not Kit.worn(ben.economy, "left"))
s:refused(officer, "seize " .. ben.id .. " cash", "error")
police.exhibits.database = nil
assert(not file(officer, "giveback 1") and inventory(ben) == before and #police.exhibits.list == 0)
assert(police.firearms.bySerial[exhibit.serial].state == 1 and #police.firearms:of(ben.number) == 4)
assert(file(officer, "giveback 1") == "gone" and inventory(ben) == before)

-- A nested bag and a sort inside of it go the same way.
local pack = Kit.worn(ben.economy, "back")
local briefcase
for _, thing in pairs(pack.slots) do if thing.id == "briefcase" then briefcase = thing.key end end
s:accepted(officer, "seize " .. ben.id .. " " .. briefcase .. " haze")
assert(police.exhibits.list[1].amount == 6 and police.exhibits.list[1].kind == "item")
s:accepted(officer, "seize " .. ben.id .. " " .. briefcase)
assert(police.exhibits.list[2].good == "briefcase" and not inventory(ben):find(briefcase, 1, true))

-- With no room left a bag stays in the evidence room.
s:change(ben, function(e)
    for _, hand in ipairs({"left", "right"}) do Kit.wear(e, hand, Kit.fill("suitcase", {bat = 36})) end
    Kit.pack(e, {bat = 36, water = 12})
    e.pocket = Kit.fill("pocket", {water = 14})
end)
before = inventory(ben)
assert(file(officer, "giveback 3") == "full" and not file(officer, "giveback 2"))
assert(#police.exhibits.list == 1 and inventory(ben) ~= before)
file(chief, "destroy 3")
assert(#police.exhibits.list == 0)

-- Cuffs: what the hands hold moves into a worn bag, and a drawn weapon counts as put away with its number unchanged.
s:accepted(officer, "cuff " .. ben.id .. " 0")
s:change(ben, function(e)
    outfit(e)
    e.locker = nil
    Kit.wear(e, "left", nil)
    Kit.wear(e, "right", Bags.article("pistol"))
end)
numbers = police.firearms:serials(ben, ben.economy)
local armed = numbers[Kit.worn(ben.economy, "right")]
police:observe(ben)
ben.state.weapon = 4
s:run(0.1)
assert(ben.state.weapon == 4 and armed)
police.bonds:cuff(ben, 2)
assert(not ben.state.weapon and not Kit.worn(ben.economy, "right") and Kit.count(ben.economy.pocket, "pistol") == 1)
assert(police.firearms.bySerial[armed].state == 1 and #police.firearms:of(ben.number) == 3)

-- Another search or a return of the person moves nothing a second time.
before = inventory(ben)
local revision = ben.economy.revision
police.bonds:cuff(ben, 1)
police.bonds:join(ben)
assert(inventory(ben) == before and ben.economy.revision == revision)

-- Without room it stays in the hand, locked until the cuffs are off.
local function full(e)
    e.pocket, e.worn = Kit.fill("pocket", {water = 15}), Bags.new("worn")
    Kit.wear(e, "left", Kit.fill("suitcase", {knife = 1}))
    Kit.wear(e, "right", Bags.article("pistol"))
end
police.bonds:cuff(ben)
s:change(ben, full)
before, revision = inventory(ben), ben.economy.revision
local bag = Bags.new("sports")
assert(not ground:book(ida, ida.economy, bag.key, {x = ben.x, z = ben.z - 1, yaw = 0, floor = 0}, bag))
ben.yaw = 0
f:send(ben, "econ view " .. bag.key)
assert(ben.opened == bag.key)
police.bonds:cuff(ben, 1)
assert(inventory(ben) == before and ben.economy.revision == revision and not ben.opened)
key = Kit.worn(ben.economy, "left").key
for _, request in ipairs({"use worn 4", "quick 1", "draw", "drop worn 4 pocket 0", "drop worn 3 pocket 0", "drop " .. key .. " 1 pocket 0",
    "lay worn 3", "lift " .. bag.key .. " worn 0", "bind 1 pistol", "pawn worn 4"}) do
    f:action(ben, request, "busy")
end
f:action(ben, "view " .. bag.key, "busy")
f:action(ben, "view", "busy")
f.sent = {}
f:send(ben, "econ lift " .. bag.key)
local answered
for _, entry in ipairs(f.sent) do answered = answered or entry[1] == ben.id and entry[2] == "econ lift busy" end
assert(answered and inventory(ben) == before and not ben.opened and not ben.state.weapon)
s:face(officer, ben)
list = found("search " .. ben.id)
assert(list:find("worn\tpistol\t1\tTV%-%d+\thand\t0") and list:find(key .. "\tsuitcase\t1\t\thand\t0") and list:find(key .. "\tknife\t1\t\tsuitcase\t1"))

-- The next time the cuffs find room. A failed save leaves everything in the hand, and the cuffs close anyway.
police.bonds:cuff(ben)
s:change(ben, function(e) e.pocket = Bags.new("pocket") end)
before = inventory(ben)
f.store.failed = true
police.bonds:cuff(ben, 2)
f.store.failed = nil
assert(ben.state.cuffs == 2 and inventory(ben) == before)
local record = Record.encode(ben.economy)
sim:leave(ben.id)
ben = f:join(3, "Ben")
assert(ben.state.cuffs == 2 and Kit.count(ben.economy.pocket, "pistol") == 1 and not Kit.worn(ben.economy, "right"))
assert(Kit.worn(ben.economy, "left").id == "suitcase" and Record.encode(ben.economy) ~= record)
before = inventory(ben)
sim:leave(ben.id)
ben = f:join(3, "Ben")
assert(inventory(ben) == before, "A second return moves nothing")
assert(#police.firearms:of(ben.number) == 1)

-- A full pile takes a part of what the hand holds, the rest stays there.
police.bonds:cuff(ben)
s:change(ben, function(e)
    e.pocket, e.worn = Kit.fill("pocket", {knife = 15, haze = 6}), Bags.new("worn")
    for slot = 1, 32 do if not e.pocket.slots[slot] then Bags.stow(e.pocket, Bags.article("apple")) end end
    Kit.wear(e, "left", Bags.article("haze", 7))
end)
police.bonds:cuff(ben, 2)
assert(Kit.count(ben.economy.pocket, "haze") == 8 and Kit.worn(ben.economy, "left").count == 5)
police.bonds:cuff(ben)

-- Somebody unconscious is searched without cuffs, with both hands full.
s:change(ben, full)
require("games.linden.economy.recovery").asleep(sim.service, ben)
ben.economy.rest = 100
s:face(officer, ben)
list = found("search " .. ben.id)
assert(list:find("worn\tpistol\t1\tTV%-%d+\thand\t0") and list:find("knife\t1\t\tsuitcase\t1"))
s:accepted(officer, "seize " .. ben.id .. " worn pistol")
assert(not Kit.worn(ben.economy, "right") and Kit.worn(ben.economy, "left"))
ben.economy.rest, ben.state.ragdoll = 0, nil

-- The register: laying a bag down gives its weapon away, and whoever picks it up gets a new number. Taking it out of the
-- open bag does the same. The cuffs of somebody who reaches into a bag from afar stay without effect.
s:change(ben, function(e)
    e.pocket, e.worn = Bags.new("pocket"), Bags.new("worn")
    Kit.wear(e, "left", Kit.fill("sports", {pistol = 2}))
end)
police:observe(ben)
local own = police.firearms:of(ben.number)
assert(#own == 2)
s:put(ben, Scene.field.x + 3, Scene.field.z)
key = Kit.worn(ben.economy, "left").key
f:action(ben, "lay " .. Kit.at(ben.economy.worn, "sports"), "laid")
assert(#police.firearms:of(ben.number) == 0 and own[1].state == 2 and own[2].state == 2)
local entry = ground:reach(sim.world, ben, key)
s:put(ida, ben.x, ben.z, ben.yaw)
s:change(ida, function(e) e.pocket, e.worn = Bags.new("pocket"), Bags.new("worn") end)
f:action(ida, "view " .. key, "ready")
f:action(ida, "drop " .. Kit.at(entry.bag, "pistol") .. " pocket 0", "moved", ida.economy.revision .. "." .. entry.revision)
local taken = police.firearms:of(ida.number)
assert(#taken == 1 and taken[1].serial ~= own[1].serial and taken[1].serial ~= own[2].serial)
f.sent = {}
f:send(ben, "econ lift " .. key)
assert(#police.firearms:of(ben.number) == 1 and #police.firearms:of(ida.number) == 1)
s:close()
