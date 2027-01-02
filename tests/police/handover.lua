-- A weapon keeps its number in the register on its way through a bag that lies on the ground.
local Bags = require("games.linden.economy.bags")
local Keys = require("games.linden.economy.keys")
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local s = Scene.new()
local sim, f, officer, ben, ida = s.sim, s.f, s.officer, s.ben, s.ida
local ground, arms = sim.service.ground, s.police.firearms
local held, gone, laid = arms.held, arms.gone, arms.laid

local function numbers(player)
    local list = {}
    for _, entry in ipairs(arms:of(player.number)) do list[#list + 1] = entry.serial end
    table.sort(list)
    return table.concat(list, " ")
end

-- Start over with empty registers, both people next to each other and one bag in the hand of Ben.
local function prepare(bag)
    arms.list, arms.bySerial = {}, {}
    s:put(ben, Scene.field.x + 3, Scene.field.z)
    s:put(ida, ben.x, ben.z, ben.yaw)
    for _, player in ipairs({ben, ida}) do
        s:change(player, function(e)
            e.pocket, e.worn, e.locker = Bags.new("pocket"), Bags.new("worn"), nil
            if player == ben then Kit.wear(e, "left", bag) end
        end)
    end
end

-- Ben lays the bag down. Returns its name.
local function lay(id)
    f:action(ben, "lay " .. Kit.at(ben.economy.worn, id), "laid")
    for key in pairs(ground:spots(ben.x, ben.z)) do
        local entry = ground:reach(sim.world, ben, key)
        if entry and entry.bag.id == id then return key end
    end
end

local function move(player, key, request, status)
    f:action(player, "view " .. key, "ready")
    f:action(player, request, status or "moved", player.economy.revision .. "." .. ground:reach(sim.world, player, key).revision)
end

local function lift(player, key)
    f:send(player, "econ lift " .. key)
    assert(not ground:reach(sim.world, player, key), "The bag still lies there")
end

-- A weapon that was just bought has no number before the bag goes down. Afterwards it belongs to whoever takes it out.
prepare(Kit.fill("sports", {pistol = 2}))
local key = lay("sports")
local first, second = arms.list[1], arms.list[2]
assert(#arms.list == 2 and numbers(ben) == "")
for _, entry in ipairs(arms.list) do assert(entry.state == laid and entry.bag == key and entry.owner == ben.number) end
move(ida, key, "drop " .. Kit.at(ground:reach(sim.world, ida, key).bag, "pistol") .. " pocket 0")
assert(numbers(ida) == first.serial and first.owner == ida.number and first.state == held and first.bag == "")
assert(second.state == laid)

-- The files call it laid down, with the person who had it last.
f.sent = {}
f:send(officer, "file arms " .. second.serial)
local answer
for _, entry in ipairs(f.sent) do answer = answer or entry[1] == officer.id and entry[2]:match("^file arms\n.*") end
assert(answer:find(second.serial .. "\t" .. ben.number .. "\t" .. laid .. "\t", 1, true) and arms.states[laid] == "Abgelegt")

-- Back into the bag, and the whole bag to somebody else.
move(ida, key, "drop " .. Kit.at(ida.economy.pocket, "pistol") .. " " .. key .. " 0")
assert(numbers(ida) == "" and first.state == laid and first.bag == key)
lift(ida, key)
assert(#arms.list == 2 and #arms:of(ida.number) == 2 and numbers(ben) == "")
s:run(0.6)
assert(#arms.list == 2 and #arms:of(ida.number) == 2)

-- A refused save leaves the number where the weapon is.
prepare(Kit.fill("sports", {pistol = 1}))
f.store.failed = true
f:action(ben, "lay " .. Kit.at(ben.economy.worn, "sports"), "error")
assert(#arms.list == 1 and arms.list[1].state == held and arms.list[1].bag == "")
f.store.failed = nil
key = lay("sports")
f.store.failed = true
f:send(ida, "econ lift " .. key)
assert(arms.list[1].state == laid and arms.list[1].owner == ben.number)
f.store.failed = nil
lift(ida, key)
assert(#arms.list == 1 and numbers(ida) == arms.list[1].serial)

-- Only the numbers inside the bag go with it, just as a search shows them. The one in the pocket stays.
prepare(Kit.fill("sports", {pistol = 1}))
s:change(ben, function(e) e.pocket = Kit.fill("pocket", {pistol = 1}) end)
local serials = arms:serials(ben, ben.economy)
local kept = serials[ben.economy.pocket.slots[1]]
key = lay("sports")
assert(numbers(ben) == kept and #arms.list == 2)

-- Two pistols change places with one request.
s:change(ida, function(e) e.pocket = Kit.fill("pocket", {pistol = 1}) end)
s.police:observe(ida)
local mine = numbers(ida)
local other = arms.list[1].state == laid and arms.list[1] or arms.list[2]
move(ida, key, "drop " .. Kit.at(ida.economy.pocket, "pistol") .. " " .. Kit.at(ground:reach(sim.world, ida, key).bag, "pistol"))
assert(numbers(ida) == other.serial and arms.bySerial[mine].bag == key and #arms.list == 3)
lift(ben, key)

-- A nested bag counts as part of the outermost one, also when it leaves that on its own.
local case = Kit.fill("briefcase", {pistol = 1})
local suitcase = Kit.fill("suitcase", {pistol = 1})
assert(not Bags.stow(suitcase, case))
prepare(suitcase)
key = lay("suitcase")
assert(arms.list[1].bag == key and arms.list[2].bag == key)
move(ida, key, "drop " .. Kit.at(ground:reach(sim.world, ida, key).bag, "briefcase") .. " worn 0")
assert(#arms:of(ida.number) == 1 and #arms.list == 2)
lift(ben, key)
assert(#arms:of(ben.number) == 1 and #arms:of(ida.number) == 1 and #arms.list == 2)

-- A bag gets another name if one with the same lies around. Its weapon goes by the new one.
prepare(Kit.fill("sports", {pistol = 1}))
local twin = Kit.worn(ben.economy, "left").key
local double = {id = "pack", key = twin, slots = {}}
assert(not ground:book(ida, ida.economy, twin, {x = ben.x + 2, z = ben.z, yaw = 0, floor = 0}, double))
key = lay("sports")
assert(key ~= twin and arms.list[1].bag == key)
lift(ida, key)
assert(numbers(ida) == arms.list[1].serial and #arms.list == 1)

-- A bag from before this register knew bags. Its weapon gets a number once somebody takes it, the others keep theirs.
prepare(Kit.fill("sports", {}))
local old = Kit.fill("sports", {pistol = 1})
old.key = Keys.next()
assert(not ground:book(ida, ida.economy, old.key, {x = ben.x, z = ben.z + 0.8, yaw = 0, floor = 0}, old))
assert(#arms.list == 0)
lift(ida, old.key)
assert(#arms.list == 1 and #arms:of(ida.number) == 1)

-- Seized from whoever picked it up, it comes back to them with the same number.
s:face(officer, ida)
s:accepted(officer, "cuff " .. ida.id .. " 2")
s:accepted(officer, "seize " .. ida.id .. " " .. old.key)
assert(arms.list[1].state == arms.seized and arms.list[1].owner == ida.number)
f:send(officer, "file giveback " .. s.police.exhibits.list[1].id)
assert(#arms.list == 1 and numbers(ida) == arms.list[1].serial)
s:accepted(officer, "cuff " .. ida.id .. " 0")

-- A figure that starts over takes along what it has on it. A weapon in a bag on the ground keeps its number and has no
-- owner until somebody takes it.
prepare(Kit.fill("sports", {pistol = 1}))
key = lay("sports")
s:change(ben, function(e) e.pocket = Kit.fill("pocket", {pistol = 1}) end)
s.police:observe(ben)
local left = arms.list[1]
assert(#arms.list == 2 and left.state == laid)
arms:purge(ben.number)
assert(#arms.list == 1 and arms.list[1] == left and arms.bySerial[left.serial] == left and not left.owner)
local files = f.inbox[officer.id].files
for _, query in ipairs({"", " " .. left.serial}) do
    files.answers.arms = nil
    f:send(officer, "file arms" .. query)
    local row = files.answers.arms.rows[1]
    assert(row.serial == left.serial and row.owner == "" and row.name == "" and row.state == laid and not row.licensed)
end
f:send(officer, "file person " .. ida.number)
s:pocket(ben, {})
lift(ida, key)
assert(#arms:of(ida.number) == 1 and arms:of(ida.number)[1] == left and left.state == held and left.bag == "")

-- An entry without its weapon ends as soon as somebody takes the bag.
prepare(Kit.fill("sports", {pistol = 1, apple = 1}))
key = lay("sports")
local stray = {serial = "TV-00000", good = "pistol", owner = ben.number, state = laid, bag = key, at = clock.unix()}
arms.list[2], arms.bySerial[stray.serial] = stray, stray
lift(ida, key)
assert(numbers(ida) == arms.list[1].serial and stray.state == gone and stray.bag == "")
s:close()
