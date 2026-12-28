local Ground = require("games.linden.scenery.ground")
local Terrain = require("games.linden.island.terrain")
local bounds = require("games.linden.island.atlas").bounds
local facade = require("games.linden.scenery.facade")
local release = require("engine.client.release_meshes")
local Horizon = {}
Horizon.__index = Horizon
local abs, floor, max = math.abs, math.floor, math.max
local width = 768
local reaches = {2200, 3300, 4300}
local split = {0.55, 0.92, 1.25}

-- Divide patches only near the player. All leaf edges coincide with the 48 m scene grid.
local function divide(self, required, queue, x, z, size)
    if x > bounds.right or x + size < bounds.left or z > bounds.bottom or z + size < bounds.top then return end
    local half = size / 2
    local dx, dz = abs(x + half - self.cx), abs(z + half - self.cz)
    local gapX, gapZ = max(0, dx - half), max(0, dz - half)
    if gapX*gapX + gapZ*gapZ > reaches[self.range]^2 then return end
    local radius = (self.range + 1) * 48
    if size > 48 and max(gapX, gapZ) < max(radius, size * split[self.detail]) then
        divide(self, required, queue, x, z, half)
        divide(self, required, queue, x + half, z, half)
        divide(self, required, queue, x, z + half, half)
        divide(self, required, queue, x + half, z + half, half)
        return
    end
    local near = max(dx, dz) <= radius
    if near and z == -24 and x >= -72 and x <= 24 then return end
    local key = x .. "/" .. z .. "/" .. (near and 0 or size)
    local patch = self.patches[key] or (self.required and self.required[key])
    if not patch then patch = {key = key, x = x, z = z, size = size, near = near} end
    required[key] = patch
    if not patch.mesh then
        patch.distance = dx*dx + dz*dz
        queue[#queue + 1] = patch
    end
end

local function sea()
    local g = Geometry.new()
    local w, y = 4800, Terrain.sea
    g:triangle(-w,y,-w, -w,y,w, w,y,-w, 0x06388794)
    g:triangle(w,y,-w, -w,y,w, w,y,w, 0x06388794)
    g:upload()
    return g
end

-- Both shop rows have the same roof profile and are absent from the island skyline.
-- Reuse one facade mesh with an inset ground floor behind the fitted cafe.
local function shops()
    local g, row = Geometry.new(), {seed = 0}
    for i = 1, 3 do
        local x = (i - 2) * 12.8
        facade(g, {x = x, index = i}, row, 2)
        g:box(x, 2, -5.5, 12.76, 4.12, 10.6, 0x45646b)
    end
    g:upload()
    return g
end

-- The farthest corner must fit inside the 7 km far plane, even when looking up.
local function sky()
    local g, w, h, color = Geometry.new(), 4600, 1800, 0x08ffffff
    local points = {{-w,-w}, {w,-w}, {w,w}, {-w,w}}
    for i, a in ipairs(points) do
        local b = points[i % 4 + 1]
        g:triangle(a[1],-h,a[2], b[1],-h,b[2], a[1],h,a[2], color)
        g:triangle(a[1],h,a[2], b[1],-h,b[2], b[1],h,b[2], color)
    end
    g:triangle(-w,h,-w, w,h,-w, -w,h,w, color)
    g:triangle(w,h,-w, w,h,w, -w,h,w, color)
    g:upload()
    return g
end

function Horizon.new()
    return setmetatable({
        patches = {}, nearby = {}, rows = {}, water = sea(), sky = sky(),
        range = 2, detail = 2,
    }, Horizon)
end

function Horizon:setQuality(range, detail)
    if self.range == range and self.detail == detail then return end
    self.range, self.detail, self.dirty = range, detail, true
end

function Horizon:request(cx, cz)
    self.cx, self.cz, self.dirty = cx, cz, false
    local required, queue = {}, {}
    local x0, z0 = floor((cx + 24) / width) * width - 24, floor((cz + 24) / width) * width - 24
    local roots = math.ceil(reaches[self.range] / width)
    for i = -roots, roots do
        for j = -roots, roots do
            divide(self, required, queue, x0 + i * width, z0 + j * width, width)
        end
    end
    release(self.required, self.patches, required)
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    self.required, self.queue = required, queue
end

-- Swap complete covers together so each building belongs to exactly one mesh.
local function publish(self)
    release(self.patches, self.required)
    self.patches, self.required, self.nearby, self.rows = self.required, nil, {}, {}
    for _, patch in pairs(self.patches) do
        if patch.near then self.nearby[#self.nearby + 1] = patch end
    end
    for origin = -48, 0, 48 do
        local dx, dz = self.cx - origin, self.cz
        if max(abs(dx), abs(dz)) > (self.range + 1) * 48 and dx*dx + dz*dz <= reaches[self.range]^2 then
            self.shops = self.shops or shops()
            self.rows[#self.rows + 1] = origin
        end
    end
end

function Horizon:update(player, warmup, tiles, deadline)
    local x = tiles and tiles.cx or floor(player.x / 48 + 0.5) * 48
    local z = tiles and tiles.cz or floor(player.z / 48 + 0.5) * 48
    if self.dirty or x ~= self.cx or z ~= self.cz then self:request(x, z) end
    if self.required then
        if deadline and #self.queue > 0 and clock.now() >= deadline then return end
        deadline = deadline or (clock.now() + (warmup and 10 or self.detail == 1 and 0.0015 or 0.003))
        while #self.queue > 0 do
            local patch = table.remove(self.queue)
            patch.mesh = Ground.patch(patch)
            if #self.queue > 0 and clock.now() >= deadline then return end
        end
        if tiles and #tiles.queue > 0 then return end
        publish(self)
    end
    if tiles then tiles:publish() end
end

-- A shadow pass gives its reach in metres. Only a wide one also needs the distant patches.
function Horizon:draw(renderer, camera, shadow)
    local dx, dz = math.sin(camera.yaw), -math.cos(camera.yaw)
    local close = camera.reflected or (shadow and shadow < self.range * 48 + 48)
    local patches = close and self.nearby or self.patches
    for _, p in pairs(patches) do
        local x, z = p.x + p.size / 2 - camera.eye.x, p.z + p.size / 2 - camera.eye.z
        local visible = camera.overview or x * dx + z * dz > -p.size * 0.71 - 16
        if shadow then visible = max(abs(x), abs(z)) < shadow + p.size / 2 end
        if visible then
            renderer:draw(p.mesh, 0, 0, 0, 0, 0, 0)
        end
    end
    if not shadow and not camera.reflected then
        for _, x in ipairs(self.rows) do
            if camera.overview or (x - camera.eye.x) * dx - camera.eye.z * dz > -24 then
                renderer:draw(self.shops, x, 0, 0, 0, 0, 0)
            end
        end
    end
    if not shadow then
        renderer:draw(self.water, camera.eye.x, 0, camera.eye.z, 0, 0, 0)
        renderer:draw(self.sky, camera.eye.x, camera.eye.y, camera.eye.z, 0, 0, 0)
    end
end

return Horizon
