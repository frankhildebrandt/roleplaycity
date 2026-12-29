local Collision = require("engine.world.collision")
local Terrain = require("games.linden.island.terrain")
local Rain = {}
Rain.__index = Rain

function Rain.new()
    return setmetatable({}, Rain)
end

-- A column ends on the highest solid. Older quay interiors have walls but no roof collider.
function Rain.surface(world, x, z, sample)
    local y = math.max(Terrain.level(x, z), sample and sample(x, z) or world:height(x, z))
    local cell = world.grid:at(x, z)
    if not cell then return y end
    for _, shop in ipairs(cell.shops) do
        if z <= cell.z and z >= cell.z - 11 and math.abs(x - shop.door.x) < 6.4 then return y + 16 end
    end
    for _, box in ipairs(cell.solids) do
        local top = (box.y or 0) + box.h
        if top > y and not world.open[box.id] and Collision.overlaps(box, x, z, 0.22) then y = top end
    end
    return y
end

local function random(x, z, n)
    return (math.sin(x * 13.523 + z * 54.391 + n * 79.213) * 43758.5453) % 1
end

-- Overlapping patches regenerate identical drops. Only the GPU animates the fall.
local function build(world, cx, cz)
    local g = Geometry.new()
    local sample = world.terrain and world.terrain.sampler and world.terrain.sampler()
    for i = cx - 18, cx + 17 do
        for j = cz - 18, cz + 17 do
            for n = 0, 3 do
                local x, z = i + random(i, j, n), j + random(i, j, n+4)
                g:particle(x, Rain.surface(world, x, z, sample), z, random(i, j, n+8), random(i, j, n+12))
            end
        end
    end
    g:upload()
    return g
end

function Rain:draw(renderer, world, eye, climate)
    if not climate or climate.weather[2] <= 0.001 then return end
    local x, z = math.floor(eye.x / 8 + 0.5) * 8, math.floor(eye.z / 8 + 0.5) * 8
    if self.x ~= x or self.z ~= z or self.world ~= world then
        if self.mesh then self.mesh:release() end
        self.mesh, self.x, self.z, self.world = build(world, x, z), x, z, world
    end
    renderer:particles(self.mesh)
end

return Rain
