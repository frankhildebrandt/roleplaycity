local Tiles = require("engine.client.tiles")
local Objects = require("engine.client.objects")
local Lens = require("engine.client.lens")
local shader = require("engine.client.shader")
local Scene = {}
Scene.__index = Scene

function Scene.new(world, style, fonts)
    return setmetatable({
        world = world, style = style, fonts = fonts,
        horizon = style.scenery.horizon and style.scenery.horizon.new(),
        fixtures = style.scenery.fixtures and style.scenery.fixtures.new(),
        precipitation = style.scenery.precipitation and style.scenery.precipitation.new(),
        objects = world.objects and Objects.new(world.objects),
        renderer = Renderer.new(style.shadowSize, shader("world.vs"), shader("world.fs")),
        tiles = Tiles.new(world.grid, style.scenery), door = style.scenery.door and style.scenery.door(), avatars = {},
    }, Scene)
end

function Scene:configure(graphics)
    if not self.graphics then self.lens = Lens.new(self.renderer) end
    self.graphics = graphics
    self.range, self.detail = graphics.range, graphics.detail
    self.renderer:sight(({2080, 3140, 4090})[self.range])
end

-- Reuse terrain and unchanged models between edits, including across undo and redo.
function Scene:replace(world, reload)
    self.tiles:release()
    self.tiles = Tiles.new(world.grid, self.style.scenery)
    self.objects:replace(world.objects, reload)
    self.world = world
end

-- Pose each avatar once so the camera, shadows and color pass agree about its position.
function Scene:update(player, actors, time, warmup)
    if self.style.scenery.update then self.style.scenery.update(self.world, time) end
    local range, detail = self.range or 2, self.detail or 2
    self.tiles:setQuality(range, detail)
    if self.horizon then self.horizon:setQuality(range, detail) end
    if self.objects then self.objects:setQuality(range, detail) end
    warmup = warmup or not self.tiles.x
        or (player.x - self.tiles.x)^2 + (player.z - self.tiles.z)^2 > 144^2
    self.tiles:update(player, warmup and 10 or nil)
    if self.horizon then self.horizon:update(player, warmup, self.tiles) end
    if self.objects then self.objects:update(player) end
    for id in pairs(self.avatars) do
        if not actors[id] then self.avatars[id] = nil end
    end
    for id, actor in pairs(actors) do
        local avatar = self.avatars[id] or self.style.avatar.new(id)
        self.avatars[id] = avatar
        if avatar.animate then avatar:animate(actor, time, actors, self.world) end
    end
end

function Scene:draw(player, actors, camera, time, shadow)
    local renderer = self.renderer
    for _, tile in pairs(self.tiles.loaded) do
        local cell = tile.cell
        local dx, dz = cell.x - player.x, cell.z - player.z
        local visible = camera.overview or dx * math.sin(camera.yaw) - dz * math.cos(camera.yaw) > -55
        if camera.reflected and tile.detail == 2 then visible = false end
        if (shadow and math.max(math.abs(dx), math.abs(dz)) < 70) or (not shadow and visible) then
            renderer:draw(tile.mesh, cell.x, 0, cell.z, 0, 0, 0)
            if self.door then
                for _, door in ipairs(cell.doors) do
                    if not door.object and self.style.scenery.drawDoor then
                        self.style.scenery.drawDoor(renderer, self.door, door, self.world)
                    elseif not door.object and not self.world.open[door.id] then
                        renderer:draw(self.door, door.x, 0, door.z, 0, 0, 0)
                    end
                end
            end
        end
    end
    if self.world.vehicles then self.world.vehicles:draw(renderer, camera, shadow) end
    if self.objects then self.objects:draw(renderer, camera, shadow) end
    if self.horizon then self.horizon:draw(renderer, camera, shadow) end
    for id, avatar in pairs(self.avatars) do
        if shadow or id ~= player.id or not camera.inside then
            local actor = actors[id]
            local distance = math.sqrt((actor.x - camera.eye.x)^2 + (actor.z - camera.eye.z)^2)
            avatar:draw(renderer, actor, time, distance)
        end
    end
end

-- The mirrored camera also sees the local player's body in first person.
local function mirrored(camera, plane)
    local function reflect(point)
        return {x = point.x, y = 2 * plane - point.y, z = point.z}
    end
    return {eye = reflect(camera.eye), target = reflect(camera.target), yaw = camera.yaw,
            centerX = camera.centerX, reflected = true}
end

function Scene:colorPass(player, actors, camera, time, climate)
    local renderer, style = self.renderer, self.style
    local eye, target = camera.eye, camera.target
    if style.scenery.lights then
        style.scenery.lights(renderer, self.world.grid:at(player.x, player.z), player, climate)
    end
    local fov = self.graphics and self.graphics.fov or style.fov
    renderer:begin(eye.x, eye.y, eye.z, target.x, target.y, target.z, fov, style.sky, style.horizon,
                   self.world.environment and climate.seconds or time, style.farPlane, camera.centerX)
    self:draw(player, actors, camera, time, false)
    if self.fixtures then self.fixtures:draw(renderer, camera, self.objects, climate) end
end

function Scene:render(player, actors, camera, time, guides)
    local renderer, style = self.renderer, self.style
    local climate = self.world.environment or style.preview
    local sun = climate and climate.light or style.sun
    if climate then
        local solar = climate.sun
        renderer:atmosphere(solar[1], solar[2], solar[3], climate.lamps, unpack(climate.weather))
    end
    local x, z = math.floor(player.x * 2) / 2, math.floor(player.z * 2) / 2
    renderer:beginShadow(x, z, sun[1], sun[2], sun[3], 46, camera.ground or self.world:height(x, z))
    self:draw(player, actors, camera, time, true)
    renderer:endShadow()

    local reflections = not self.graphics or self.graphics.reflections
    local plane = reflections and style.scenery.reflection and style.scenery.reflection(self.world, player, climate)
    if plane and renderer:beginReflection(plane) then
        self:colorPass(player, actors, mirrored(camera, plane), time, climate)
        renderer:endReflection()
    end
    for _, avatar in pairs(self.avatars) do
        if avatar.contacts then avatar:contacts(renderer, camera.eye) end
    end
    window.begin()
    if self.lens then self.lens:begin(self, camera, player.id, time) end
    self:colorPass(player, actors, camera, time, climate)
    if self.precipitation then self.precipitation:draw(renderer, self.world, camera.eye, climate) end
    if style.scenery.labels then
        overlay.beginSigns(camera.eye.x, camera.eye.y, camera.eye.z)
        for _, tile in pairs(self.tiles.loaded) do
            if tile.detail <= (self.style.scenery.labelDetail and self.style.scenery.labelDetail(tile.cell) or 0) then
                style.scenery.labels(self.fonts, tile.cell, self.world.open, self.world)
            end
        end
        overlay.endSigns()
    end
    if guides then guides() end
    renderer:finish()
    if self.lens then renderer:endEffects() end
end

return Scene
