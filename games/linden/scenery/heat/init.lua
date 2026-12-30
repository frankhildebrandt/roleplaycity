local Heat = require("games.linden.environment.heat")
local Underfoot = require("games.linden.island.underfoot")
local Sources = require("games.linden.scenery.heat.sources")
local Shimmer = {}
Shimmer.__index = Shimmer
local ahead = {25, 60, 110, 180}

function Shimmer.new()
    return setmetatable({chimneys = {}}, Shimmer)
end

-- Share of asphalt, paving and sand along the view. Meadows, forests and water stay cool.
local function hotGround(eye, yaw)
    local hot = 0
    for _, distance in ipairs(ahead) do
        local kind = Underfoot.surface(eye.x + math.sin(yaw) * distance, eye.z - math.cos(yaw) * distance, 0)
        if kind == "stone" or kind == "sand" then hot = hot + 1 / #ahead end
    end
    return hot
end

-- Look at the ground four times a second and follow slowly, so nothing jumps while the camera turns.
function Shimmer:ground(eye, yaw, time)
    local dt = math.max(0, time - (self.time or -1e9))
    self.time = time
    if not self.checked or time < self.checked or time - self.checked > 0.25 then
        self.checked, self.target = time, hotGround(eye, yaw)
    end
    self.share = (self.share or 0) + (self.target - (self.share or 0)) * (1 - math.exp(-2.5 * dt))
    return self.share
end

-- Tell the renderer about hot air in view, once per frame after atmosphere(). Without any there is nothing to tell and
-- nothing to draw.
function Shimmer:update(renderer, world, tiles, player, camera, time)
    local climate = world.environment
    if not climate or player.state and player.state.depth then return end
    if self.tiles ~= tiles then self.tiles, self.chimneys = tiles, Sources.chimneys(tiles) end
    local eye, noon = camera.eye, Heat.noon(climate)
    local strength = noon > 0 and noon * self:ground(eye, camera.yaw or 0, time) or 0
    local clear = camera.inside and 0 or math.sqrt((player.x - eye.x)^2 + (player.z - eye.z)^2) + 0.6
    local columns = Sources.near(self.chimneys, world.vehicles, eye, clear, Heat.plume(climate))
    if strength > 0.02 or #columns > 0 then renderer:heat(strength, world:height(player.x, player.z), columns) end
end

return Shimmer
