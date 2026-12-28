local Terrain = require("games.linden.island.terrain")
local exposure = require("games.linden.island.exposure")
local shore = require("games.linden.island.shore")
local floor, sin = math.floor, math.sin
local Spray = {spacing = 0.8, reach = 40, step = 16, near = -34, far = -2}
Spray.__index = Spray

function Spray.new()
    return setmetatable({}, Spray)
end

local function random(i, j, n)
    return (sin(i * 12.989 + j * 78.233 + n * 37.719) * 43758.5453) % 1
end

-- Seeds above two tell the shader that a particle rises with the breakers. The fraction holds the exposure.
local function build(cx, cz)
    local g, count, spacing = Geometry.new(), 0, Spray.spacing
    local steps = floor(Spray.reach / spacing)
    local a, b = floor(cx / spacing), floor(cz / spacing)
    for i = a - steps, a + steps do
        for j = b - steps, b + steps do
            local x, z = (i + random(i, j, 1)) * spacing, (j + random(i, j, 2)) * spacing
            local distance = shore(x, z)
            if distance > Spray.near and distance < Spray.far then
                local open = exposure(x, z)
                if open > 0.3 then
                    g:particle(x, Terrain.sea, z, distance, 2 + floor(random(i, j, 3) * 64) + 0.99 * open)
                    count = count + 1
                end
            end
        end
    end
    if count == 0 then return end
    g:upload()
    return g
end

-- Only broken water throws spray, so a calm sea and places away from the coast need no mesh at all.
function Spray:draw(renderer, world, eye, climate)
    if not climate or climate.weather[1] < 0.3 or not world.terrain then return end
    local x, z = floor(eye.x / Spray.step + 0.5) * Spray.step, floor(eye.z / Spray.step + 0.5) * Spray.step
    if self.x ~= x or self.z ~= z then
        if self.mesh then self.mesh:release() end
        self.mesh, self.x, self.z = nil, x, z
        if math.abs(shore(x, z)) < Spray.reach - Spray.near then self.mesh = build(x, z) end
    end
    if self.mesh then renderer:particles(self.mesh) end
end

return Spray
