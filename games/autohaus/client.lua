local style = require("games.linden.client")
local objects = require("games.autohaus").layout.objects
local scenery = setmetatable({}, {__index = style.scenery})
local lamps = {}

for _, item in ipairs(objects.all) do
    if item.shape.id == "autohaus_ringlicht" then lamps[#lamps + 1] = item end
end

-- Static GLBs only carry albedo. Keep the optional local lighting with the example client.
function scenery.lights(renderer, cell, player)
    style.scenery.lights(renderer, cell, player)
    for _, lamp in ipairs(lamps) do
        if (lamp.x - player.x)^2 + (lamp.z - player.z)^2 < 45^2 then
            renderer:light(lamp.x, lamp.y, lamp.z, 6.35, 0xffddaa, 0.39)
        end
    end
end

return setmetatable({scenery = scenery}, {__index = style})
