local style = require("games.linden.client")
local objects = require("games.autohaus").layout.objects
local scenery = setmetatable({}, {__index = style.scenery})
local lights = require("games.linden.placements.lamps").showroom(objects, 1)

function scenery.lights(renderer, cell, player, climate)
    style.scenery.lights(renderer, cell, player, climate)
    lights(renderer, cell, player)
end

return setmetatable({scenery = scenery}, {__index = style})
