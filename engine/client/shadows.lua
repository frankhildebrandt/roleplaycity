local Shadows = {}
Shadows.__index = Shadows
local near = {span = 40, lead = 11}
local wide = {{span = 150, step = 7}, {span = 620, step = 28}}
local tallest, maxAge = 15, 3
local skyStep, skyAge = 9, 6
local stage = 30

function Shadows.new(resolution)
    return setmetatable({layers = {{}, {}}, resolution = resolution or 2048}, Shadows)
end

-- Low light throws shadows from houses far outside the layer. The renderer culls the rest.
local function reach(span, sun)
    local flat = math.sqrt(sun[1]^2 + sun[3]^2) / math.max(0.05, sun[2])
    return span * 0.71 + math.min(150, 1.6 * tallest * flat)
end

-- Redraw before the edge of a tall building's shadow has moved by half a texel.
local function stale(layer, plan, focus, sun, now, resolution)
    local last = layer.sun
    if not last or now < layer.time or now - layer.time > maxAge then return true end
    if (focus.x - layer.x)^2 + (focus.z - layer.z)^2 > plan.step^2 then return true end
    local length = math.sqrt(sun[1]^2 + sun[2]^2 + sun[3]^2)
    local turn = math.sqrt((sun[1] - last[1])^2 + (sun[2] - last[2])^2 + (sun[3] - last[3])^2) / length
    return turn * tallest > 0.4 * plan.span / resolution * (sun[2] / length)^2
end

local function refresh(scene, i, layer, plan, focus, camera, sun, now)
    scene.renderer:beginLayer(i, focus.x, focus.y, focus.z, sun[1], sun[2], sun[3], plan.span)
    scene:scenery(focus, camera, reach(plan.span, sun))
    scene.renderer:endShadow()
    layer.x, layer.z, layer.time, layer.sun = focus.x, focus.z, now, {sun[1], sun[2], sun[3]}
end

-- Wide layers hold only scenery. Fill both once, then refresh the older one at most once per frame.
function Shadows:wide(scene, focus, camera, sun, now)
    local oldest
    for i, plan in ipairs(wide) do
        local layer = self.layers[i]
        if stale(layer, plan, focus, sun, now, self.resolution) then
            if not layer.sun then refresh(scene, i, layer, plan, focus, camera, sun, now)
            elseif not oldest or layer.time < self.layers[oldest].time then oldest = i end
        end
    end
    if oldest then refresh(scene, oldest, self.layers[oldest], wide[oldest], focus, camera, sun, now) end
end

-- The visible sky depends on the scenery alone. Estimate it again after a few steps or streamed tiles.
function Shadows:sky(scene, focus, camera, now)
    local last = self.cover
    if not last or now < last.time or now - last.time > skyAge
        or (focus.x - last.x)^2 + (focus.z - last.z)^2 > skyStep^2 then
        scene.renderer:beginCover(focus.x, focus.y, focus.z)
        scene:scenery(focus, camera, 100)
        scene.renderer:endCover()
        self.cover = {x = focus.x, z = focus.z, time = now}
    end
    scene.renderer:bakeSky()
end

-- Estimate it with the next frame, for example because the light of windows belongs to it now.
function Shadows:renewSky()
    self.cover = nil
end

-- Draw the scenery around one lamp at a time, so its light stops at walls.
function Shadows:lamp(scene)
    local x, y, z, reach = scene.renderer:beginLamp()
    if reach == 0 then return end
    local point = {x = x, y = y, z = z}
    scene:scenery(point, {eye = point, yaw = 0}, reach)
    scene.renderer:endLamp()
end

-- Moving lamps look at scenery, vehicles and people anew in every frame.
function Shadows:spots(scene, player, actors, now)
    local renderer, place = scene.renderer, 0
    while true do
        local x, y, z, range, yaw = renderer:beginSpot(place)
        if range == 0 then return end
        local lamp = {x = x, y = y, z = z}
        scene:draw(lamp, actors, {eye = lamp, yaw = yaw, lamp = true}, now, range)
        place = renderer:endSpot()
    end
end

-- Keep the people and vehicles around for the lamps before the renderer chooses among these. Every lamp draws them, and a
-- soft shadow hides details, so they all count as far away.
function Shadows:movers(scene, player, actors, camera, now)
    local point = camera.free and camera.eye or player
    if scene.renderer:beginMovers(point.x, camera.eye.y, point.z, stage) then
        scene:movers(player, actors, {eye = camera.eye, yaw = camera.yaw, lamp = true, coarse = 40}, now, stage)
        scene.renderer:endMovers()
    end
end

-- The near layer also shows people and moving doors. Place it ahead of the camera.
function Shadows:draw(scene, player, actors, camera, sun, now)
    self:spots(scene, player, actors, now)
    local point = camera.free and camera.eye or player
    local focus = {x = point.x, y = camera.floor or scene.world:height(point.x, point.z), z = point.z}
    self:sky(scene, focus, camera, now)
    self:lamp(scene)
    scene.renderer:castMovers()
    self:wide(scene, focus, camera, sun, now)
    local x, z = focus.x + math.sin(camera.yaw) * near.lead, focus.z - math.cos(camera.yaw) * near.lead
    scene.renderer:beginLayer(0, x, focus.y, z, sun[1], sun[2], sun[3], near.span)
    scene:draw(player, actors, camera, now, reach(near.span, sun))
    scene.renderer:endShadow()
end

return Shadows
