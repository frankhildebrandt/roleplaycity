local base = require("games.linden.client")
local game = require("games.polizei")
local Lamps = require("games.linden.placements.lamps")
local scenery = setmetatable({}, {__index = base.scenery})
local lights = Lamps.station(game.layout.objects, 1)

function scenery.lights(renderer, tiles, climate)
    base.scenery.lights(renderer, tiles, climate)
    lights(renderer)
end

return setmetatable({scenery = scenery}, {__index = base})
