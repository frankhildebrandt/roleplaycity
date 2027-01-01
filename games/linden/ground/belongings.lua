local Appearance = require("games.linden.gear.appearance")
local Levels = require("games.linden.levels")
local Walk = require("games.linden.klint.sidewalk")
-- The bags that lie around the player, as the server lists them.
local Belongings = {}
Belongings.__index = Belongings
local range = 60

function Belongings.new()
    return setmetatable({}, Belongings)
end

-- Pavements in Klint are drawn a little above the walking surface.
local function height(world, spot)
    if not spot.y then
        local lift = spot.floor == 0 and spot.z > 10000 and Walk.lift(spot.x, spot.z) or 0
        spot.y = Levels.view(world, spot.floor):height(spot.x, spot.z) + lift
    end
    return spot.y
end

-- Inside a building only the rooms in use are drawn, and nothing that lies in the others.
local function shown(interior, spot)
    spot.state = spot.state or {floor = spot.floor}
    return not interior or interior:visible(spot)
end

function Belongings:draw(renderer, world, camera, interior)
    for _, spot in pairs(world.belongings or {}) do
        local distance = math.sqrt((spot.x - camera.eye.x)^2 + (spot.z - camera.eye.z)^2)
        if distance < range and shown(interior, spot) and renderer:visible(spot.x, height(world, spot) + 0.3, spot.z, 0.6) then
            Appearance.lying(renderer, spot.id, spot.x, spot.y, spot.z, spot.yaw, distance)
        end
    end
end

return Belongings
