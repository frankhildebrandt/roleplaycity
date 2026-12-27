local Tiles = require("engine.client.tiles")
local shader = require("engine.client.shader")
local Scene = {}
Scene.__index = Scene

function Scene.new(world, style, fonts)
    return setmetatable({
        world = world, style = style, fonts = fonts,
        renderer = Renderer.new(style.shadowSize, shader("world.vs"), shader("world.fs")),
        tiles = Tiles.new(world.grid, style.scenery), door = style.scenery.door and style.scenery.door(), avatars = {},
    }, Scene)
end

-- Pose each avatar once so the camera, shadows and color pass agree about its position.
function Scene:update(player, actors, time, warmup)
    self.tiles:update(player, warmup and 10 or nil)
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
        local visible = dx * math.sin(camera.yaw) - dz * math.cos(camera.yaw) > -40
        if (shadow and math.max(math.abs(dx), math.abs(dz)) < 70) or (not shadow and visible) then
            renderer:draw(tile.mesh, cell.x, 0, cell.z, 0, 0, 0)
            if self.door and tile.detail == 0 then
                for _, door in ipairs(cell.doors) do
                    if not self.world.open[door.id] then renderer:draw(self.door, door.x, 0, door.z, 0, 0, 0) end
                end
            end
        end
    end
    for id, avatar in pairs(self.avatars) do
        if shadow or id ~= player.id or not camera.inside then
            local actor = actors[id]
            local distance = math.sqrt((actor.x - camera.eye.x)^2 + (actor.z - camera.eye.z)^2)
            avatar:draw(renderer, actor, time, distance)
        end
    end
end

function Scene:render(player, actors, camera, time)
    local renderer, style = self.renderer, self.style
    local eye, target, sun = camera.eye, camera.target, style.sun
    local x, z = math.floor(player.x * 2) / 2, math.floor(player.z * 2) / 2
    renderer:beginShadow(x, z, sun[1], sun[2], sun[3], 46)
    self:draw(player, actors, camera, time, true)
    renderer:endShadow()

    if style.scenery.lights then
        style.scenery.lights(renderer, self.world.grid:at(player.x, player.z), player)
    end
    window.begin()
    renderer:begin(eye.x, eye.y, eye.z, target.x, target.y, target.z, style.fov, style.sky, style.horizon, time)
    self:draw(player, actors, camera, time, false)
    if style.scenery.labels then
        for _, tile in pairs(self.tiles.loaded) do
            if tile.detail == 0 then style.scenery.labels(self.fonts, tile.cell, self.world.open) end
        end
    end
    renderer:finish()
end

return Scene
