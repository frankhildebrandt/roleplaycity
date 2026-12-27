local game = require("games.shop")
local linden = require("games.linden.client")
local scenery = setmetatable({}, {__index = linden.scenery})

function scenery.lights(renderer, cell, player)
    linden.scenery.lights(renderer, cell, player)
    for _, lamp in ipairs(game.lights) do
        if (lamp.x - player.x)^2 + (lamp.z - player.z)^2 < 25^2 then
            renderer:light(lamp.x, lamp.y, lamp.z, 4.7, 0xffe6b3, 0.44)
        end
    end
end

return setmetatable({scenery = scenery}, {__index = linden})
