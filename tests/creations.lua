-- The articles that the project leadership creates in the game.
local shelf = require("tests.creations.shelf").new()
require("tests.creations.numbers")
require("tests.creations.bags")
require("tests.creations.service")
require("tests.creations.restart")(function() return shelf end, shelf.lose)
require("tests.creations.police")
if not dedicated then require("tests.creations.ui") end
