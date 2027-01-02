-- The amounts that the project lead sets in the game: who may do it, what a change means for everybody at once, how it is
-- taken back, and what the page about the economy shows.
local Rates = require("games.linden.treasury.rates")
local Scene = require("tests.treasury.rates_scene")
local unix = clock.unix
clock.unix = function() return Scene.now end
for _, part in ipairs({"catalog", "access", "change", "effect", "pay", "city", "undo"}) do
    require("tests.treasury.rates_" .. part)
end
clock.unix = unix
Rates.reset()
print("PASS treasury.rates | fields and bounds, leadership only, changes at once, undo, half hours, city, alerts and recall")
