-- An offer moves nothing. Only the meeting hands do, and then both figures at once.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = require("tests.handover.scene")
local Service = require("games.linden.handover.service")
local s = Scene.new()
local ben, ida, doctor, firearms = s.ben, s.ida, s.doctor, s.police.firearms

-- A part of a stack. Until the hands meet everything stays where it is.
s:stock(ben, {haze = 5, spark = 3})
s:stock(ida, {haze = 2})
assert(s:offer(ben.economy.pocket, "haze", 2) == ("sent %d 15 2 × Hafennebel"):format(ida.id), s:told(ben))
assert(s:told(ida) == ("asked %d 15 2 × Hafennebel"):format(ben.id), s:told(ida))
assert(not s:told(doctor) and not ben.state.pass and Scene.total("haze", ben) == 5)
s:pass(ben, "accept")
assert(not ben.state.pass and not s:told(ben))
s:pass(ida, "accept")
s:both("begin")
assert(ben.state.pass == 1 and ida.state.pass == 2 and ben.state.passPeer == ida.id and ida.state.passPeer == ben.id)
assert(not ben.state.passGood and not ida.state.passGood and math.abs(ben.yaw) < 1e-6 and math.abs(math.abs(ida.yaw) - math.pi) < 1e-6)
s:run(Service.contact - 0.3)
assert(not ben.state.passed and Scene.total("haze", ben) == 5 and Scene.total("haze", ida) == 2)
s:run(0.5)
assert(ben.state.passed and ida.state.passed and Scene.total("haze", ben) == 3 and Scene.total("haze", ida) == 4)
s:pass(ben, "cancel")
assert(ben.state.pass and not s:told(ben))
s:run(1.2)
s:both("end done")
assert(not ben.state.pass and not ida.state.pass and not ben.state.passed and not ben.handover and not ida.handover)

local function give(bag, id, count)
    assert(s:offer(bag, id, count):match("^sent"), s:told(ben))
    s:pass(ida, "accept")
    s:run(Service.length + 0.3)
    return s:told(ida)
end

-- A whole stack.
assert(give(ben.economy.pocket, "spark") == "end done")
assert(Scene.total("spark", ben) == 0 and Scene.total("spark", ida) == 3)

-- A bag moves with everything inside, down to the innermost one, and every weapon keeps its number.
s:change(ben, function(e)
    local case = Kit.fill("briefcase", {pistol = 1, spark = 4})
    local pack = Kit.pack(e, {apple = 3, pistol = 1})
    assert(not Bags.stow(pack, case))
    Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
end)
local entries = firearms:of(ben.number)
firearms:follow(ben)
entries = firearms:of(ben.number)
assert(#entries == 3)
local serials, pack = firearms:serials(ben, ben.economy), Kit.worn(ben.economy, "back")
local code, inside, kept = Codec.encode(pack), {}, nil
Bags.each(pack, function(thing) inside[#inside + 1] = serials[thing] end)
Bags.each(Kit.worn(ben.economy, "hip"), function(thing) kept = serials[thing] end)
assert(#inside == 2 and kept)
s:offer(ben.economy.worn, "pack")
assert(s:told(ida):find("Rucksack mit ", 1, true) and not s:told(ida):find("TV%-"))
s:pass(ida, "accept")
assert(ben.state.passGood == "pack" and ida.state.passGood == "pack")
s:run(Service.length + 0.3)
assert(not Kit.worn(ben.economy, "back") and Codec.encode(Kit.worn(ida.economy, "back")) == code)
for _, serial in ipairs(inside) do
    assert(firearms.bySerial[serial].owner == ida.number and firearms.bySerial[serial].state == 1)
end
firearms:follow(ben)
firearms:follow(ida)
assert(#firearms:of(ben.number) == 1 and #firearms:of(ida.number) == 2 and firearms:of(ben.number)[1].serial == kept)
assert(#firearms.list == 3)

-- A single pistol in the hand is visible and changes its owner in the register.
s:stock(ben, {})
s:change(ben, function(e) Kit.wear(e, "left", Bags.article("pistol")) end)
firearms:follow(ben)
local serial = firearms:of(ben.number)[1].serial
require("games.linden.combat").toggle(ben, "pistol")
assert(s:offer(ben.economy.worn, "pistol") and s:told(ida):match("Pistole$"))
s:pass(ida, "accept")
assert(ben.state.passGood == "pistol" and ben.state.passLeft and not ida.state.passLeft and not ben.state.weapon)
s:run(Service.length + 0.3)
assert(firearms.bySerial[serial].owner == ida.number and #firearms:of(ben.number) == 0 and Scene.total("pistol", ben, ida) == 3)

-- The same on chairs. Nobody turns around for it.
s:stock(ben, {apple = 1})
ben.state.sitting, ida.state.sitting, ben.yaw, ida.yaw = true, true, 1, 2
ben.standing, ida.standing = {x = ben.x, z = ben.z, yaw = 1}, {x = ida.x, z = ida.z, yaw = 2}
assert(give(ben.economy.pocket, "apple") == "end done" and ben.yaw == 1 and ida.yaw == 2 and Scene.total("apple", ben) == 0)
s:close()
