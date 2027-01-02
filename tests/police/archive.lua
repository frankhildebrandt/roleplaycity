-- Registers, licences and the evidence room in the files.
local Bags = require("games.linden.economy.bags")
local Kit = require("tests.luggage")
local Registration = require("games.linden.vehicles.registration")
local Scene = require("tests.police.scene")
local Wire = require("games.linden.records.wire")
local s = Scene.new()
local sim, f, chief, officer, ben = s.sim, s.f, s.chief, s.officer, s.ben
local police = s.police

local function ask(player, message)
    f.sent = {}
    f:send(player, "file " .. message)
    for i = #f.sent, 1, -1 do
        local lines = f.sent[i][1] == player.id and Wire.split(f.sent[i][2], "\n")
        if lines and lines[1] == "file " .. (message:match("^%l+")) then return lines end
    end
end

local function refused(player, message, reason)
    ask(player, message)
    for _, entry in ipairs(f.sent) do
        if entry[1] == player.id and entry[2] == "file refused\n" .. reason then return end
    end
    error(message .. " was not refused with " .. reason)
end

-- Everybody starts with a driving licence and without one for weapons.
local page = ask(officer, "person " .. ben.number)
assert(page[4] == "licence\tdrive\t1\t\t" and page[5] == "licence\tarms\t0\t\t")
refused(officer, "licence " .. ben.number .. " drive 0", "rights")
refused(chief, "licence " .. ben.number .. " boat 0", "invalid")
refused(chief, "licence " .. chief.number .. " arms 1", "self")
ask(chief, "licence " .. ben.number .. " drive 0")
assert(s:answer(ben, "told")[1] == "told drive0")
ask(chief, "licence " .. ben.number .. " arms 1")
page = ask(officer, "person " .. ben.number)
assert(page[4]:match("^licence\tdrive\t0\t%d+\t.+") and page[5]:match("^licence\tarms\t1\t%d+\t.+"))

-- Every pistol gets its own number when it is bought, and the number stays until it is sold.
s:pocket(ben, {pistol = 2})
s:run(0.6)
local list = police.firearms:of(ben.number)
assert(#list == 2 and list[1].serial ~= list[2].serial)
local arms = ask(officer, "arms " .. list[1].serial:lower())
assert(#arms == 3 and arms[3]:match("^" .. list[1].serial:gsub("%-", "%%-") .. "\t" .. ben.number .. "\t1\t%d+\t1\tPistole\t"))
s:pocket(ben, {pistol = 1})
s:run(0.6)
assert(#police.firearms:of(ben.number) == 1 and #police.firearms.list == 2)
assert(#ask(officer, "person " .. ben.number) == 6)

-- The register of cars shows plate, model and keeper, towed cars first.
local cars = ask(officer, "cars ")
assert(tonumber(Wire.split(cars[2], "\t")[1]) > 60)
local car = sim.world.vehicles.list[3]
police.impound:tow(car, "Mira")
car.holder = ben
cars = ask(officer, "cars ")
assert(cars[3] == Registration.of(3) .. "\t0\t" .. ben.number .. "\tkey\tHof am Autohaus\t" .. car.spec.name .. "\t" .. ben.characterName .. "\t0", cars[3])
assert(#ask(officer, "cars " .. Registration.of(3):lower()) == 3)

-- Label, give back and destroy.
s:face(officer, ben)
s:accepted(officer, "cuff " .. ben.id .. " 1")
s:accepted(officer, "seize " .. ben.id .. " pocket pistol")
s:pocket(ben, {water = 3})
s:accepted(officer, "seize " .. ben.id .. " pocket water")
ask(officer, "label 1 Fundort Hosentasche links")
refused(officer, "label 9 x", "gone")
refused(officer, "label 1 " .. ("x"):rep(121), "invalid")
local room = ask(officer, "exhibits hosentasche")
assert(#room == 3 and room[3]:match("Fundort Hosentasche links$"))
refused(officer, "destroy 1", "rights")
s:put(ben, ben.x + 40, ben.z)
refused(officer, "giveback 1", "owner")
s:face(officer, ben)
s:pocket(ben, {})
ask(officer, "giveback 2")
assert(Kit.count(ben.economy.pocket, "water") == 3 and #police.exhibits.list == 1)
s:change(ben, function(e)
    e.pocket = Kit.fill("pocket", {water = 15})
    Kit.wear(e, "left", Bags.article("bat"))
    Kit.wear(e, "right", Bags.article("coffee"))
end)
refused(officer, "giveback 1", "full")
s:change(ben, function(e) e.pocket, e.worn = Bags.new("pocket"), Bags.new("worn") end)
ask(officer, "giveback 1")
assert(Kit.count(ben.economy.pocket, "pistol") == 1 and #police.exhibits.list == 0 and #police.firearms:of(ben.number) == 1)
s:accepted(officer, "seize " .. ben.id .. " pocket pistol")
ask(chief, "destroy 3")
assert(#police.exhibits.list == 0 and #police.firearms:of(ben.number) == 0)

-- The clinic has no access, and another figure starts with a clean slate.
Scene.shift(s.doctor, 8)
s:run(0.6)
for _, verb in ipairs({"exhibits", "cars", "arms", "papers", "wanted"}) do
    f.sent = {}
    assert(not ask(s.doctor, verb .. " "))
end
police:purge(ben.number)
assert(police.licences:valid(ben.number, "drive") and #police.firearms:of(ben.number) == 0)
s:close()
