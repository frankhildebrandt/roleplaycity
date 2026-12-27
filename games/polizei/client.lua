-- Illuminate the same hanging lamps that the demo places, including rotated groups.
local base = require("games.linden.client")
local game = require("games.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local scenery = setmetatable({}, {__index = base.scenery})
local lamps = {}

for _, item in ipairs(game.layout.objects.all) do
    if item.shape.id == "polizei_deckenlicht" or item.shape.id == "polizei_zellenlicht" then
        lamps[#lamps + 1] = item
    end
end

function scenery.lights(renderer, cell, player)
    base.scenery.lights(renderer, cell, player)
    for _, lamp in ipairs(lamps) do
        local distance = (lamp.x - player.x)^2 + (lamp.z - player.z)^2
        if lamp.shape.id == "polizei_zellenlicht" and distance < 5.2^2 then
            renderer:light(lamp.x, lamp.y - 0.10, lamp.z, 4.12, 0xffe6bc, 0.38)
        elseif lamp.shape.id == "polizei_deckenlicht" and distance < 7^2 then
            renderer:light(lamp.x, lamp.y - 0.12, lamp.z, 4.85, 0xffd69f, 0.475)
        end
    end
end

local function view(client)
    Doors.display(client.world)
    return base.view(client)
end

return setmetatable({scenery = scenery, view = view}, {__index = base})
