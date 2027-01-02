-- Nobody takes back a change once somebody has decided about the same amount again, not even if that led to the same value.
local Money = require("games.linden.economy.money")
local Scene = require("tests.treasury.rates_scene")
local s = Scene.new()
local nora = s:join(2, "Nora", {leadership = true})

-- Ada raises the basic pay, Nora raises it further and then decides on the value of Ada.
s:ask("set basic 10000 12000", "done")
s:ask("set basic 12000 15000", "done", nora)
s:ask("set basic 15000 12000", "done", nora)
s:ask("undo 1", "changed")
assert(Money.salary == 12000)

-- Taken back once is taken back for good, also after the same change was made again.
s = Scene.new()
s:ask("set basic 10000 12000", "done")
s:ask("undo 1", "done")
s:ask("set basic 10000 12000", "done")
s:ask("undo 1", "changed")
assert(Money.salary == 12000)
