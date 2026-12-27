local Ground = require("games.linden.scenery.ground")
local Terrain = require("games.linden.island.terrain")
local Horizon = {}
Horizon.__index = Horizon
local abs, floor, max = math.abs, math.floor, math.max
local width, reach = 768, 3300

-- Divide patches only near the player. All leaf edges coincide with the 48 m scene grid.
local function divide(list, x, z, size, cx, cz)
    local half = size / 2
    local dx, dz = x + half - cx, z + half - cz
    local gap = max(abs(dx), abs(dz)) - half
    if gap > reach then return end
    if size > 48 and gap < max(150, size * 0.92) then
        divide(list, x, z, half, cx, cz)
        divide(list, x + half, z, half, cx, cz)
        divide(list, x, z + half, half, cx, cz)
        divide(list, x + half, z + half, half, cx, cz)
        return
    end
    local near = max(abs(dx), abs(dz)) <= 144
    if near and z == -24 and x >= -72 and x <= 24 then return end
    local key = x .. "/" .. z .. "/" .. (near and 0 or size)
    list[key] = {key = key, x = x, z = z, size = size, near = near, distance = dx*dx + dz*dz}
end

local function sea()
    local g = Geometry.new()
    local w, y = 3900, Terrain.sea
    g:triangle(-w,y,-w, -w,y,w, w,y,-w, 0x06388794)
    g:triangle(w,y,-w, -w,y,w, w,y,w, 0x06388794)
    g:upload()
    return g
end

local function sky()
    local g, w, color = Geometry.new(), 3700, 0x08ffffff
    local points = {{-w,-w}, {w,-w}, {w,w}, {-w,w}}
    for i, a in ipairs(points) do
        local b = points[i % 4 + 1]
        g:triangle(a[1],-w,a[2], b[1],-w,b[2], a[1],w,a[2], color)
        g:triangle(a[1],w,a[2], b[1],-w,b[2], b[1],w,b[2], color)
    end
    g:triangle(-w,w,-w, w,w,-w, -w,w,w, color)
    g:triangle(w,w,-w, w,w,w, -w,w,w, color)
    g:upload()
    return g
end

function Horizon.new()
    return setmetatable({patches = {}, water = sea(), sky = sky()}, Horizon)
end

function Horizon:request(cx, cz)
    local required, queue = {}, {}
    local x0, z0 = floor((cx + 24) / width) * width - 24, floor((cz + 24) / width) * width - 24
    for i = -5, 5 do
        for j = -5, 5 do
            divide(required, x0 + i * width, z0 + j * width, width, cx, cz)
        end
    end
    for key, patch in pairs(required) do
        if not self.patches[key] then queue[#queue + 1] = patch end
    end
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    self.required, self.queue, self.cx, self.cz = required, queue, cx, cz
end

-- Keep the old horizon until the replacement patches are ready. Travel clears the distant view.
function Horizon:update(player, warmup)
    local x, z = floor(player.x / 48 + 0.5) * 48, floor(player.z / 48 + 0.5) * 48
    if x ~= self.cx or z ~= self.cz then
        self:request(x, z)
    end
    if not self.required then return end
    local deadline = clock.now() + (warmup and 10 or 0.003)
    while #self.queue > 0 do
        local patch = table.remove(self.queue)
        patch.mesh = Ground.patch(patch)
        self.patches[patch.key] = patch
        if clock.now() >= deadline then return end
    end
    for key, patch in pairs(self.patches) do
        if not self.required[key] then
            patch.mesh:release()
            self.patches[key] = nil
        end
    end
    self.required = nil
end

function Horizon:draw(renderer, camera, shadow)
    local dx, dz = math.sin(camera.yaw), -math.cos(camera.yaw)
    for _, p in pairs(self.patches) do
        local x, z = p.x + p.size / 2 - camera.eye.x, p.z + p.size / 2 - camera.eye.z
        local visible = camera.overview or x * dx + z * dz > -p.size * 0.74
        if camera.reflected and not p.near then visible = false end
        if (shadow and max(abs(x), abs(z)) < 70) or (not shadow and visible) then
            renderer:draw(p.mesh, 0, 0, 0, 0, 0, 0)
        end
    end
    if not shadow then
        renderer:draw(self.water, self.cx, 0, self.cz, 0, 0, 0)
        renderer:draw(self.sky, camera.eye.x, camera.eye.y, camera.eye.z, 0, 0, 0)
    end
end

return Horizon
