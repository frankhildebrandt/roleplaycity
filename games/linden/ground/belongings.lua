local Appearance = require("games.linden.gear.appearance")
local Levels = require("games.linden.levels")
local Walk = require("games.linden.klint.sidewalk")
local Walkways = require("games.linden.walkways.plan")
-- The bags that lie around the player, as the server lists them.
local Belongings = {}
Belongings.__index = Belongings
local range = 60

function Belongings.new()
    return setmetatable({}, Belongings)
end

-- The ground around a bag on its own floor, as it is drawn. Feet see the stairs of a pier as a slope and the pavements
-- in Klint a little too low.
local function ground(world, spot)
    local pier = spot.floor == Walkways.level and Walkways.locate(spot.x, spot.z)
    if pier then
        return function(x, z) return world:height(x, z) + Walkways.step(pier, (z - pier.z) * pier.facing) end
    end
    local layer = Levels.view(world, spot.floor)
    local paved = spot.floor == 0 and spot.z > 10000
    return function(x, z) return layer:height(x, z) + (paved and Walk.lift(x, z) or 0) end
end

local function visible(renderer, world, spot)
    if not spot.height then
        spot.height = ground(world, spot)
        spot.y = spot.height(spot.x, spot.z)
    end
    return renderer:visible(spot.x, spot.y + 0.3, spot.z, 0.6)
end

-- Inside a building only the rooms in use are drawn, and nothing that lies in the others.
local function shown(interior, spot)
    spot.state = spot.state or {floor = spot.floor}
    return not interior or interior:visible(spot)
end

function Belongings:draw(renderer, world, camera, interior)
    for _, spot in pairs(world.belongings or {}) do
        local distance = math.sqrt((spot.x - camera.eye.x)^2 + (spot.z - camera.eye.z)^2)
        if distance < range and shown(interior, spot) and visible(renderer, world, spot) then
            Appearance.lying(renderer, spot, spot.height, distance)
        end
    end
end

return Belongings
