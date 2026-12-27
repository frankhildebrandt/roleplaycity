local style = require("games.linden.client")
local objects = require("games.autohaus").layout.objects
local scenery = setmetatable({}, {__index = style.scenery})
local lights = require("games.linden.placements.lamps").showroom(objects, 1)

function scenery.lights(renderer, tiles, climate)
    style.scenery.lights(renderer, tiles, climate)
    lights(renderer)
end

return setmetatable({scenery = scenery}, {__index = style})
