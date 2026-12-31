local Ground = require("games.linden.scenery.ground")
local Sea = require("games.linden.scenery.sea")
local Water = require("games.linden.island.water")
local Atlas = require("games.linden.island.atlas")
local facade = require("games.linden.scenery.facade")
local release = require("engine.client.release_meshes")
local drain = require("engine.client.drain")
local Horizon = {}
Horizon.__index = Horizon
local abs, floor, max = math.abs, math.floor, math.max
local width = 768
local sight = require("engine.client.sight")
local split = {0.55, 0.92, 1.25, 2.25}

-- Divide patches only near the player. All leaf edges coincide with the 48 m scene grid.
local function divide(self, required, queue, x, z, size)
    local bounds = z > 10000 and Atlas.klint.bounds or Atlas.bounds
    if x > bounds.right or x + size < bounds.left or z > bounds.bottom or z + size < bounds.top then return end
    local half = size / 2
    local dx, dz = abs(x + half - self.cx), abs(z + half - self.cz)
    local gapX, gapZ = max(0, dx - half), max(0, dz - half)
    if gapX*gapX + gapZ*gapZ > sight[self.range].reach^2 then return end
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
    local full = self.detail == 4 and not near
    local key = x .. "/" .. z .. "/" .. (near and 0 or size) .. (full and "/u" or "")
    local patch = self.patches[key] or (self.required and self.required[key])
    if not patch then patch = {key = key, x = x, z = z, size = size, near = near, full = full} end
    required[key] = patch
    if not patch.mesh then
        patch.distance = dx*dx + dz*dz
        queue[#queue + 1] = patch
    end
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

-- The diagonal of the sky box must stay inside the far plane even when looking up.
local function sky(w, h)
    local g, color = Geometry.new(), 0x08ffffff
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

function Horizon.new(baked)
    return setmetatable({
        shelf = baked and baked:shelf(baked.plan.patch),
        patches = {}, rows = {}, known = {}, batch = TerrainBatch.new(), water = Sea.horizon(4800), sky = sky(4600,1800),
        range = 2, detail = 2,
    }, Horizon)
end

function Horizon:setQuality(range, detail)
    if self.range == range and self.detail == detail then return end
    if (range > 3) ~= (self.range > 3) then
        local extended = range > 3
        self.sky:release()
        self.water:release()
        self.sky = extended and sky(12500, 4900) or sky(4600, 1800)
        self.water = Sea.horizon(extended and 12800 or 4800)
        self.farPlane = extended and 19000 or nil
    end
    self.range, self.detail, self.dirty = range, detail, true
end

-- The near end of a queue comes first and from the disk. In a hurry all patches are needed at once, so let the disk have
-- the largest ones there, which take the generator longest.
local function farther(a, b) return a.distance > b.distance end

local function lighter(a, b)
    if a.size ~= b.size then return a.size < b.size end
    return a.distance > b.distance
end

function Horizon:request(cx, cz, cache, hurry)
    self.cx, self.cz, self.dirty = cx, cz, false
    local required, queue = {}, {}
    local x0, z0 = floor((cx + 24) / width) * width - 24, floor((cz + 24) / width) * width - 24
    local roots = math.ceil(sight[self.range].reach / width)
    for i = -roots, roots do
        for j = -roots, roots do
            divide(self, required, queue, x0 + i * width, z0 + j * width, width)
        end
    end
    release(self.required, self.patches, required, cache)
    table.sort(queue, hurry and lighter or farther)
    self.required, self.queue = required, queue
    if self.shelf then self.shelf:retain(queue) end
end

-- The mesh of a patch from memory, from the disk or fresh from the generator. False while the disk is busy with it,
-- unless it is needed now.
local function obtain(self, patch, cache, now, objects)
    local mesh, job = cache and cache:take(patch), nil
    if not mesh and self.shelf then
        mesh, job = self.shelf:mesh(patch, now)
        if mesh == "waiting" then return false end
        if job then patch.lamps = job:numbers() end
    end
    patch.mesh = mesh or Ground.patch(patch, objects)
    self.known[patch.key] = patch.lamps or self.known[patch.key]
    return true
end

-- Never expose the rim of the old terrain while the next cover is streaming.
function Horizon:visibility(now)
    local target = sight[self.range].haze
    local limit = self.visible or target
    local rise = self.rise
    if rise then
        local t = math.max(0, math.min(1, (now - rise.start) / rise.duration))
        limit = rise.from + (limit - rise.from) * (t*t*(3 - 2*t))
        if t == 1 then self.rise = nil end
    end
    return math.min(target, limit)
end

local function reveal(self, warmup, tiles)
    local limit = sight[self.range].haze
    if warmup then self.rise = nil end
    if limit == self.visible then return end
    local duration = tiles and tiles.transition or 0
    if self.visible and limit > self.visible and not warmup and duration > 0 then
        self.rise = {from = self:visibility(tiles.now), start = tiles.now, duration = duration}
    else
        self.rise = nil
    end
    self.visible = limit
end

-- Swap complete covers together so each building belongs to exactly one mesh.
local function publish(self, cache)
    release(self.patches, self.required, nil, cache)
    self.patches, self.required, self.rows = self.required, nil, {}
    self.batch, self.lamps = TerrainBatch.new(), {}
    for key, patch in pairs(self.patches) do
        self.batch:add(patch.mesh, patch.x, patch.z, patch.size, patch.near)
        for _, value in ipairs(self.known[key] or {}) do self.lamps[#self.lamps + 1] = value end
    end
    for origin = -48, 0, 48 do
        local dx, dz = self.cx - origin, self.cz
        if max(abs(dx), abs(dz)) > (self.range + 1) * 48 and dx*dx + dz*dz <= sight[self.range].reach^2 then
            self.shops = self.shops or shops()
            self.rows[#self.rows + 1] = origin
        end
    end
end

function Horizon:update(player, warmup, tiles, deadline, objects, loading)
    local x = tiles and tiles.cx or floor(player.x / 48 + 0.5) * 48
    local z = tiles and tiles.cz or floor(player.z / 48 + 0.5) * 48
    local cache = tiles and tiles.cache
    if self.dirty or x ~= self.cx or z ~= self.cz then self:request(x, z, cache, warmup) end
    if self.required then
        if deadline and #self.queue > 0 and clock.now() >= deadline then return end
        deadline = deadline or (clock.now() + (warmup and 10 or self.detail == 1 and 0.0015 or 0.003))
        drain(self.queue, self.shelf, cache, warmup, deadline, function(patch, now)
            local ready = obtain(self, patch, cache, now, objects)
            if ready and loading then loading:pulse() end
            return ready
        end)
        if #self.queue > 0 then return end
        if tiles and #tiles.queue > 0 then return end
        publish(self, cache)
        reveal(self, warmup, tiles)
    end
    if tiles then tiles:publish() end
end

-- A shadow pass gives its reach in metres. Only a wide one also needs the distant patches.
function Horizon:draw(renderer, camera, shadow)
    local dx, dz = math.sin(camera.yaw), -math.cos(camera.yaw)
    local close = camera.reflected or (camera.submerged and not shadow) or (shadow and shadow < self.range * 48 + 48)
    self.batch:draw(renderer, camera.eye.x, camera.eye.z, dx, dz, shadow or 0, close or false, camera.overview or false)
    if not shadow and camera.submerged then
        self.ceiling = self.ceiling or sky(40,20)
        local x, z = camera.eye.x, camera.eye.z
        renderer:draw(self.ceiling, x, Water.level(x, z) - 20, z, 0, 0, 0)
        return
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
