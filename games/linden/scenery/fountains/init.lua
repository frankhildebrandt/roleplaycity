-- Moving water of the fountains around the camera. A cell lists them in fountains = {{x =, z =, water = function}}.
local Fountains = {reach = 85, step = 16}
Fountains.__index = Fountains
local floor = math.floor

function Fountains.new()
    return setmetatable({meshes = {}}, Fountains)
end

local function nearby(grid, x, z)
    local found, r = {}, Fountains.reach
    grid:visit(x - r, z - r, x + r, z + r, function(cell)
        for _, site in ipairs(cell.fountains or {}) do
            if (site.x - x)^2 + (site.z - z)^2 < r^2 then found[("%.1f %.1f"):format(site.x, site.z)] = site end
        end
    end)
    return found
end

function Fountains:arrange(grid, x, z)
    local sites, meshes = nearby(grid, x, z), {}
    for key, mesh in pairs(self.meshes) do
        if sites[key] then meshes[key] = mesh else mesh:release() end
    end
    for key, site in pairs(sites) do meshes[key] = meshes[key] or site.water(site.x, site.z) end
    self.meshes = meshes
end

function Fountains:draw(renderer, world, eye)
    if not world.grid then return end
    local x, z = floor(eye.x / Fountains.step + 0.5) * Fountains.step, floor(eye.z / Fountains.step + 0.5) * Fountains.step
    if self.x ~= x or self.z ~= z then
        self.x, self.z = x, z
        self:arrange(world.grid, x, z)
    end
    for _, mesh in pairs(self.meshes) do renderer:particles(mesh) end
end

return Fountains
