local game = require("games.shop")
local linden = require("games.linden.client")
local scenery = setmetatable({}, {__index = linden.scenery})
local lights = require("games.linden.placements.lamps").shop(game.lights)

function scenery.lights(renderer, cell, player)
    linden.scenery.lights(renderer, cell, player)
    lights(renderer, cell, player)
end

return setmetatable({scenery = scenery}, {__index = linden})
