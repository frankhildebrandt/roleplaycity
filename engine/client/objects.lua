local Visibility = require("engine.client.object_visibility")
local predict = require("engine.client.object_stream")
local Groups = require("engine.client.object_groups")
local clear = require("table.clear")
local Objects = {}
Objects.__index = Objects

function Objects.new(placements)
    return setmetatable({
        placements = placements, cache = {}, nearby = {}, overview = {}, active = {},
        range = 2, detail = 2, lod = 1, levels = {}, queue = {}, retired = {},
    }, Objects)
end

function Objects:setQuality(range, detail, lod)
    lod = lod or 1
    if self.range == range and self.detail == detail and self.lod == lod then return end
    self.lod = lod
    self.x, self.queue, self.retired = nil, {}, {}
    self.range, self.detail, self.levels = range, detail, {}
    self.groups = nil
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
    self.placements, self.nearby, self.overview, self.region = placements, {}, {}, nil
    self.x, self.levels, self.queue, self.retired = nil, {}, {}, {}
    self.hidden, self.preview, self.groups = nil, nil, nil
    self.extras, self.scope, self.labor = nil, nil, nil
end

-- Keep a compact list for all passes and the original bucket for distant editor cameras.
function Objects:update(player, streaming)
    if self.x and (player.x - self.x)^2 + (player.z - self.z)^2 < 64 then return end
    if self.groups then self.groups:remember(self.levels) end
    local index = self.placements.visibility
    self.nearby, self.region = Visibility.collect(index, player, self.range, self.region)
    self.overview = index:at(player.x, player.z) or {}
    self.queue, self.retired = streaming and predict(self, player) or {}, {}
    self.x, self.z = player.x, player.z
    local keep = {}
    if self.preview then keep[self.preview.shape] = true end
    for _, item in ipairs(self.nearby) do keep[item.shape] = true end
    for _, item in ipairs(self.overview) do keep[item.shape] = true end
    for shape, asset in pairs(self.cache) do
        if not keep[shape] and streaming then
            self.retired[#self.retired + 1] = shape
        elseif not keep[shape] then
            release(asset)
            self.cache[shape] = nil
        end
    end
end

local function drawDraft(renderer, asset, item)
    local scale = item.scale
    if not asset.drafts[scale] then
        local g = Geometry.new()
        if item.shape.sketch then
            item.shape.sketch(g, scale)
        else
            for _, b in ipairs(item.shape.blocks) do
                g:box(b.x * scale, b.y * scale, b.z * scale, b.w * scale, b.h * scale, b.d * scale, b.color)
            end
        end
        g:upload()
        asset.drafts[scale] = g
    end
    renderer:draw(asset.drafts[scale], item.x, item.y, item.z, item.yaw, 0, 0)
end

-- A malformed work-in-progress model must not end the editing session.
function Objects:asset(shape)
    local asset = self.cache[shape]
    if asset then return asset end
    asset = {shape = shape, drafts = {}, batches = {}, prepared = {}}
    if shape.levels then
        local ok, model = pcall(StaticModel.new, shape.file, shape.cloth)
        if ok then asset.model = model
        elseif self.onerror then self.onerror(shape, model)
        else error(model) end
    end
    self.cache[shape] = asset
    return asset
end

-- Deleting a whole bucket can stall the driver too. The next visibility query rechecks every pending release.
function Objects:prepare(deadline)
    local retired, queue = self.retired, self.queue
    if #retired + #queue == 0 then return end
    deadline = math.min(deadline, clock.now() + 0.0006)
    while #retired > 0 and clock.now() < deadline do
        local shape = table.remove(retired)
        release(self.cache[shape])
        self.cache[shape] = nil
    end
    while #queue > 0 and clock.now() < deadline do
        local request = queue[#queue]
        local asset = self:asset(request.shape)
        if not request.level then
            queue[#queue] = nil
        elseif clock.now() >= deadline then
            return
        elseif asset.model:prepare(request.level, true) then
            asset.prepared[request.level] = true
            queue[#queue] = nil
        end
    end
end

-- Reuse the transform buffers and submit only batches touched by this pass.
local function append(active, asset, level, item)
    local key = item.qw and level + 3 or level
    local batch = asset.batches[key]
    if not batch then
        batch = {asset = asset, level = level, stream = {}}
        batch.tilted = item.qw ~= nil
        asset.batches[key] = batch
    end
    local stream = batch.stream
    local i = #stream
    if i == 0 then active[#active + 1] = batch end
    stream[i+1], stream[i+2], stream[i+3] = item.x, item.y, item.z
    if item.qw then
        stream[i+1], stream[i+2], stream[i+3] = item.x + item.dx, item.y + item.dy, item.z + item.dz
        stream[i+4], stream[i+5], stream[i+6] = item.scale, item.qx, item.qy
        stream[i+7], stream[i+8] = item.qz, item.qw
    else
        stream[i+4], stream[i+5] = item.yaw, item.scale
    end
end

-- Share hand offsets across the colour, reflection and shadow passes without mutating physics.
function Objects:poses(dynamic, avatars)
    if self.dynamic ~= dynamic then self.groups = nil end
    self.dynamic = dynamic
    if not dynamic then return end
    for _, item in ipairs(dynamic.moved) do
        local body = dynamic.list[dynamic.ids[item.object]]
        local avatar = body.held and avatars[body.held]
        if avatar and avatar.grip then
            item.dx, item.dy, item.dz = avatar:grip(body)
        else
            item.dx, item.dy, item.dz = 0, 0, 0
        end
    end
end

-- Local and replicated package props share the normal model cache and never enter the physics index.
function Objects:decorate(scope)
    if scope == self.scope then return end
    for _, item in ipairs(self.extras or {}) do self.levels[item] = nil end
    local extras = {}
    local world = self.placements
    for _, pack in ipairs(scope.list) do
        local group = world:group(pack.anchor)
        local height = world.height(group.x, group.z) + pack.anchor.lift
        for _, p in ipairs(pack.objects) do
            local item = group:preview(p.model, p)
            item.y = height + p.lift
            extras[#extras+1] = item
        end
    end
    self.extras, self.scope = extras, scope
end

-- Keep experimental geometry out of the committed cache, including on an undo or a failed edit.
function Objects:probe(frame)
    local old = self.labor
    if old == frame then return end
    if old then
        for key, item in pairs(old.names) do
            local fresh = frame and frame.names[key]
            if fresh and fresh.shape == item.shape then self.levels[fresh] = self.levels[item] end
            self.levels[item] = nil
        end
    end
    self.labor = frame
    if self.groups then
        for item in pairs(old and old.hidden or {}) do
            if not frame or not frame.hidden[item] then self.groups.items = nil break end
        end
        for item in pairs(frame and frame.hidden or {}) do
            if not old or not old.hidden[item] then self.groups.items = nil break end
        end
    end
end

function Objects:draw(renderer, camera, shadow)
    local sx, sz = math.sin(camera.yaw), -math.cos(camera.yaw)
    if camera.free then sx, sz = 0, 0 end
    local items = camera.overview and self.overview or self.nearby
    local moved, hidden = self.dynamic and self.dynamic.moved, self.dynamic and self.dynamic.hidden
    if renderer.group and not (self.onerror or camera.overview or camera.prediction or self.hidden or self.preview) then
        self.groups = self.groups or Groups.new()
        items = self.groups:draw(self, renderer, camera, sx, sz, shadow)
    end
    local n = #items
    local fixed = n + (moved and #moved or 0)
    local frame = self.labor
    local extras = fixed + (self.extras and #self.extras or 0)
    for i = 1, extras + (frame and #frame.items or 0) + (self.preview and 1 or 0) do
        local item = items[i] or (moved and moved[i-n]) or (self.extras and self.extras[i-fixed])
            or (frame and frame.items[i-extras]) or self.preview
        local level = item ~= self.hidden and not (hidden and hidden[item]) and not (frame and frame.hidden[item]) and
            (item == self.preview and 0 or Visibility.level(self, item, camera, sx, sz, shadow))
        if level then
            local shape = item.shape
            local asset = frame and frame.assets[shape] or self:asset(shape)
            if asset.model and not shape.broken then
                append(self.active, asset, math.min(level, #shape.levels - 1), item)
            elseif shape.blocks then
                drawDraft(renderer, asset, item)
            end
        end
    end
    for _, batch in ipairs(self.active) do
        local asset, stream = batch.asset, batch.stream
        if not self.onerror then
            renderer:objects(asset.model, batch.level, stream, batch.tilted)
        elseif not asset.shape.broken then
            local ok, err = pcall(renderer.objects, renderer, asset.model, batch.level, stream, batch.tilted)
            if not ok then self.onerror(asset.shape, err) end
        end
        clear(stream)
    end
    clear(self.active)
end

return Objects
