-- A created article passes through the hands of the police and the evidence room like everything else.
local Exhibits = require("games.linden.police.exhibits")
local Fields = require("games.linden.creations.fields")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Scene = require("tests.police.scene")
local Shelf = require("tests.creations.shelf")
require("tests.creations.reset")()
local s = Scene.new(nil, Shelf.new())
local ben, officer = s.ben, s.officer
local register = s.sim.service.creations.register
register:create({name = "Siegelring", text = "", grams = 20, w = 1, h = 1, stack = true, sign = "gem", color = "yellow", state = "open",
    note = ""}, {author = "Mira", account = "Mira"})

local function give(e, slot, count) e.pocket.slots[slot] = {id = "neuaaa", count = count} end
s:change(ben, function(e)
    e.pocket.slots = {}
    give(e, 1, 3)
    Kit.wear(e, "left", Kit.fill("shopping", {}))
    Kit.worn(e, "left").slots[1] = {id = "neuaaa", count = 2}
end)
local before = Record.encode(ben.economy):match("B.*")
s:face(officer, ben)
s:accepted(officer, "cuff " .. ben.id .. " 2")
s:accepted(officer, "search " .. ben.id)
local list = table.concat(s:answer(officer, "bags"), "\n")
assert(list:find("neuaaa\t3\t\tpocket", 1, true) and list:find("neuaaa\t2\t\tshopping", 1, true))
local rows = s.f.inbox[officer.id].police.bags.rows
local named = 0
for _, row in ipairs(rows) do if Goods[row.good].name == "Siegelring" then named = named + 1 end end
assert(named == 2)
s:accepted(officer, "seize " .. ben.id .. " pocket neuaaa")
s:accepted(officer, "seize " .. ben.id .. " " .. Kit.worn(ben.economy, "left").key)
local exhibits = s.police.exhibits.list
assert(Exhibits.title(exhibits[1]) == "3 × Siegelring" and Exhibits.title(exhibits[2]) == "Einkaufstüte mit 2 × Siegelring")
assert(not Record.encode(ben.economy):find("W0", 1, true))
-- Nobody knows the article any more, but the evidence comes back.
require("tests.creations.reset")()
assert(Exhibits.title(exhibits[1]) == "3 × Unbekannter Gegenstand")
Fields.apply(register.list[1])
for _, id in ipairs({1, 2}) do s.f:send(officer, "file giveback " .. id) end
assert(#exhibits == 0 and #Record.encode(ben.economy):match("B.*") == #before)
require("tests.creations.reset")()
