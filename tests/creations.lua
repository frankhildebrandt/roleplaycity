-- The articles that the project leadership creates in the game.
local Extras = require("games.linden.creations.extras")
local Numbers = require("games.linden.creations.numbers")
-- What the code says about real articles must be usable. The tests start without it, because they create the same numbers.
for id, extra in pairs(Extras) do
    assert(Numbers.index(id) and not extra.columns, id)
    assert(not extra.seconds or type(extra.speed) == "number", id .. " has an effect without a speed")
end
for id in pairs(Extras) do Extras[id] = nil end
local shelf = require("tests.creations.shelf").new()
require("tests.creations.numbers")
require("tests.creations.bags")
require("tests.creations.service")
require("tests.creations.restart")(function() return shelf end, shelf.lose)
require("tests.creations.storage")
require("tests.creations.police")
if not dedicated then require("tests.creations.ui") end
