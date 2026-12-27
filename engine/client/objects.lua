local Objects = {}
Objects.__index = Objects

function Objects.new(placements)
    return setmetatable({placements = placements, cache = {}, nearby = {}}, Objects)
end

local function release(asset)
    if asset.model then asset.model:release() end
    for _, mesh in pairs(asset.drafts) do mesh:release() end
end

function Objects:replace(placements, reload)
    if reload then
        for _, asset in pairs(self.cache) do release(asset) end
        self.cache = {}
    end
    self.placements, self.nearby, self.bucket = placements, {}, false
    self.hidden, self.preview = nil, nil
end

-- Keep one model per asset in the current visibility bucket, across both render passes.
function Objects:update(player)
    local nearby = self.placements.visibility:at(player.x, player.z)
    if nearby == self.bucket then return end
    self.bucket, self.nearby = nearby, nearby or {}
    local keep = {}
    if self.preview then keep[self.preview.shape] = true end
    for _, item in ipairs(self.nearby) do keep[item.shape] = true end
    for shape, asset in pairs(self.cache) do
        if not keep[shape] then
            release(asset)
            self.cache[shape] = nil
        end
    end
end

local function drawDraft(renderer, asset, item)
    local scale = item.scale
    if not asset.drafts[scale] then
        local g = Geometry.new()
        for _, b in ipairs(item.shape.blocks) do
            g:box(b.x * scale, b.y * scale, b.z * scale, b.w * scale, b.h * scale, b.d * scale, b.color)
        end
        g:upload()
        asset.drafts[scale] = g
    end
    renderer:draw(asset.drafts[scale], item.x, item.y, item.z, item.yaw, 0, 0)
end

local function visible(item, camera, sx, sz, shadow)
    local eye = camera.eye
    local dx, dz = item.cx - eye.x, item.cz - eye.z
    local distance = math.sqrt(dx * dx + dz * dz)
    local radius = item.radius
    if shadow then
        if distance > math.min(65, item.range) + radius then return end
    elseif not camera.overview and (distance > item.range + radius or dx * sx + dz * sz < -radius) then
        return
    elseif camera.overview and distance > math.max(240, item.range) + radius then
        return
    end
    if camera.reflected then
        if distance > math.min(60, radius * 28) + radius then return end
        return distance < 8 and 0 or 1
    end
    if distance < math.max(16, radius * 3.2) then return 0 end
    return distance < math.max(56, radius * 10) and 1 or 2
end

-- A malformed work-in-progress model must not end the editing session.
function Objects:asset(shape)
    local asset = self.cache[shape]
    if asset then return asset end
    asset = {shape = shape, drafts = {}, batches = {}}
    if shape.levels then
        local ok, model = pcall(StaticModel.new, shape.file)
        if ok then asset.model = model
        elseif self.onerror then self.onerror(shape, model)
        else error(model) end
    end
    self.cache[shape] = asset
    return asset
end

-- Collect all visible placements of the same model and LOD in a single transform stream.
function Objects:draw(renderer, camera, shadow)
    local sx, sz = math.sin(camera.yaw), -math.cos(camera.yaw)
    local n = #self.nearby
    for i = 1, n + (self.preview and 1 or 0) do
        local item = self.nearby[i] or self.preview
        local level = item ~= self.hidden and (item == self.preview and 0 or visible(item, camera, sx, sz, shadow))
        if level then
            local shape = item.shape
            local asset = self:asset(shape)
            if asset.model and not shape.broken then
                local index = math.min(level, #shape.levels - 1)
                local stream = asset.batches[index] or {}
                local i = #stream
                stream[i+1], stream[i+2], stream[i+3] = item.x, item.y, item.z
                stream[i+4], stream[i+5] = item.yaw, item.scale
                asset.batches[index] = stream
            elseif shape.blocks then
                drawDraft(renderer, asset, item)
            end
        end
    end
    for _, asset in pairs(self.cache) do
        for level, stream in pairs(asset.batches) do
            if not self.onerror then
                renderer:objects(asset.model, level, stream)
            elseif not asset.shape.broken then
                local ok, err = pcall(renderer.objects, renderer, asset.model, level, stream)
                if not ok then self.onerror(asset.shape, err) end
            end
            asset.batches[level] = nil
        end
    end
end

return Objects
