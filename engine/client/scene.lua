local Tiles = require("engine.client.tiles")
local Objects = require("engine.client.objects")
local Lens = require("engine.client.lens")
local Lawns = require("engine.client.lawns")
local Mirrors = require("engine.client.mirrors")
local Shadows = require("engine.client.shadows")
local shader = require("engine.client.shader")
local sight = require("engine.client.sight")
local Scene = {}
Scene.__index = Scene

function Scene.new(world, style, fonts, loading)
    if loading then loading:show("Licht und Schatten vorbereiten") end
    return setmetatable({
        world = world, style = style, fonts = fonts, loading = loading,
        horizon = style.scenery.horizon and style.scenery.horizon.new(),
        fixtures = style.scenery.fixtures and style.scenery.fixtures.new(),
        interior = style.scenery.interior and style.scenery.interior.new(),
        precipitation = style.scenery.precipitation and style.scenery.precipitation.new(),
        objects = world.objects and Objects.new(world.objects),
        renderer = Renderer.new(style.shadowSize, shader, loading and loading.refresh),
        tiles = Tiles.new(world.grid, style.scenery), door = style.scenery.door and style.scenery.door(), avatars = {}, arrivals = {},
        marks = style.scenery.marks and style.scenery.marks.new(),
        trodden = style.scenery.trodden and style.scenery.trodden.new(),
        wakes = style.scenery.wakes and style.scenery.wakes.new(),
        heat = style.scenery.heat and style.scenery.heat.new(),
        wake = style.scenery.wake and style.scenery.wake.new(),
        moorings = style.scenery.moorings and style.scenery.moorings.new(),
        toppled = style.scenery.toppled and style.scenery.toppled.new(),
        machines = style.scenery.machines and style.scenery.machines.new(),
        belongings = style.scenery.belongings and style.scenery.belongings.new(),
        shadows = Shadows.new(style.shadowSize),
        lawns = style.scenery.lawn and Lawns.new(style.scenery.lawn),
        mirrors = world.objects and style.scenery.mirrors and Mirrors.new(style.scenery.mirrors),
    }, Scene)
end

function Scene:configure(graphics)
    local refresh = self.loading and self.loading.refresh
    if self.loading then self.loading:show("Grafikeffekte vorbereiten") end
    if not self.graphics then self.lens = Lens.new(self.renderer, refresh) end
    self.graphics = graphics
    self.range, self.detail = graphics.range, graphics.detail
    self.lod = graphics.lod or 1
    self.sight = sight[self.range].haze
    self.appliedSight = nil
    self.renderer:film(graphics.film or {}, refresh)
    self.renderer:antialias(graphics.antialias or 1, refresh, graphics.focus)
    self.renderer:resolution(graphics.scale or 1)
    local size = graphics.shadowSize or self.style.shadowSize
    if size and size ~= self.shadows.resolution then
        self.renderer:shadowSize(size)
        self.shadows = Shadows.new(size)
    end
    self.shadows:renewSky()
    self.renderer:showLawn(graphics.grass or false)
    self.renderer:lampShadows(self.detail > 1, self.detail > 2 and 256 or 128, graphics.casts)
    self.renderer:grain(graphics.grain or ({256, 512, 1024, 2048})[self.detail])
end

-- Reuse terrain and unchanged models between edits, including across undo and redo.
function Scene:replace(world, reload)
    if reload then Geometry.clearPlants() end
    self.tiles:release()
    self.tiles = Tiles.new(world.grid, self.style.scenery)
    self.objects:replace(world.objects, reload)
    self.world = world
    if self.lawns then self.lawns:forget() end
end

-- Rebuild the draw list here so the next frame can start drawing as soon as the camera moves.
function Scene:stream(player, warmup)
    self.tiles.transition = self.graphics and self.graphics.transition or 0
    local loading = self.loading
    if loading then loading:show("Straßen und Häuser aufbauen") end
    local deadline = self.tiles:update(player, self.still and 0.045 or warmup and 10 or nil, warmup, loading)
    if self.horizon then
        if loading then loading:show("Küste und Landschaft aufbauen") end
        self.horizon:update(player, warmup, self.tiles, deadline, self.world.objects, loading)
    end
    if self.objects and not warmup then self.objects:prepare(deadline) end
    self.tiles:view()
end

-- Let go of everybody who has left. Another name on the same slot is another person, who must not inherit the look.
local function dismiss(avatars, actors, time)
    for id, avatar in pairs(avatars) do
        if not actors[id] or actors[id].name ~= avatar.name then
            if avatar.release then avatar:release(time) end
            avatars[id] = nil
        end
    end
end

-- The avatar on a slot, which remembers whom it shows.
function Scene:avatar(id, name)
    local avatar = self.avatars[id] or self.arrivals[id]
    if avatar then return avatar end
    avatar = self.style.avatar.new(id)
    avatar.name = name
    return avatar
end

-- Show an avatar once it has its clothes. Nothing else in the scene needs to know about the arrivals before that.
function Scene:admit(id, avatar)
    self.arrivals[id] = avatar.hidden and avatar or nil
    self.avatars[id] = not avatar.hidden and avatar or nil
end

-- Stream ordinary movement after submission. Jumps need the new scenery before we cache its shadows.
-- Pose each avatar once so the camera, shadows and color pass agree about its position.
function Scene:update(player, actors, time, warmup, defer)
    local point = self.photoCamera and self.photoCamera.eye or player
    if self.still then
        if self.still.ready and not self.still.step then return end
        self.still.time = self.still.time or time
        time = self.still.time
    end
    if self.style.scenery.update then self.style.scenery.update(self.world, time, actors) end
    if self.interior then self.interior:update(self.world, player) end
    local range, detail = self.range or 2, self.detail or 2
    self.tiles:setQuality(range, detail, self.lod)
    if self.horizon then self.horizon:setQuality(range, detail) end
    if self.objects then self.objects:setQuality(range, detail, self.lod) end
    local distance2 = self.tiles.x and (point.x - self.tiles.x)^2 + (point.z - self.tiles.z)^2
    warmup = warmup or not distance2 or distance2 > 144^2
    defer = defer and not warmup and distance2 <= 4^2
    if self.objects then
        self.objects.transition = not warmup and self.graphics and self.graphics.transition or 0
        self.objects:update(point, not warmup)
    end
    if self.toppled then self.toppled:update(self.world, self.tiles, player, time) end
    if self.machines then self.machines:update(self.world, point, time, self.lod or 1, self.tiles) end
    if not defer then self:stream(point, warmup) end
    if self.still then
        self.still.ready = self.still.ready or #self.tiles.queue == 0 and not (self.horizon and self.horizon.required)
    end
    local loading = self.loading
    if loading and next(actors) then loading:show("Figuren und Kleidung laden") end
    if loading and self.style.avatar and self.style.avatar.warm then self.style.avatar.warm(loading) end
    dismiss(self.avatars, actors, time)
    dismiss(self.arrivals, actors, time)
    for id, actor in pairs(actors) do
        local avatar = self:avatar(id, actor.name)
        if avatar.animate then
            local immediate = loading or warmup or id == player.id
            local afar = not loading and not warmup and math.sqrt((actor.x - player.x)^2 + (actor.z - player.z)^2) or nil
            avatar:animate(actor, time, actors, self.world, immediate, afar)
        end
        self:admit(id, avatar)
        if loading then loading:pulse() end
    end
    if self.style.avatar and self.style.avatar.trim then self.style.avatar.trim(time) end
    if loading then
        loading:show("Erstes Bild zeichnen")
        self.loading = nil
    end
    if self.objects then self.objects:poses(self.world.dynamic, self.avatars) end
    if defer then
        return function() self:stream(point) end
    end
end

-- Terrain, buildings and objects. A shadow pass gives its reach in metres instead of a view. In a closed room the
-- outlook replaces the view for tiles and horizon, so that nothing behind its walls is drawn. Without any window it also
-- gives a reach.
function Scene:scenery(player, camera, reach)
    local renderer, scenery = self.renderer, self.style.scenery
    local batch, i = self.tiles:view(), 0
    local outlook = not reach and scenery.outlook and scenery.outlook(camera.eye)
    local view = outlook or camera
    local span = reach or view.reach
    local all = view.overview or view.free
    local dx = all and 0 or math.sin(view.yaw)
    local dz = all and 0 or math.cos(view.yaw)
    if outlook or camera.free then player = view.eye end
    while true do
        i = batch.meshes:drawTiles(renderer, i, player.x, player.z, dx, dz,
                                   span or -1, camera.reflected or false, self.tiles.now)
        if i == 0 then break end
        if self.door then
            local draw = scenery.drawDoor
            for _, door in ipairs(batch.doors[i]) do
                if not door.object and draw then
                    draw(renderer, self.door, door, self.world, self.interior)
                elseif not door.object and not self.world.open[door.id] then
                    renderer:draw(self.door, door.x, 0, door.z, 0, 0, 0)
                end
            end
        end
    end
    if self.objects then self.objects:draw(renderer, camera, reach) end
    if self.interior then self.interior:draw(renderer, self.tiles) end
    if self.moorings then self.moorings:draw(renderer) end
    if self.toppled then self.toppled:draw(renderer) end
    if scenery.street then scenery.street(renderer, self.world, camera.eye) end
    if self.horizon then self.horizon:draw(renderer, camera, span, view) end
end

-- Vehicles, machines at work, people, what they carry and what they have laid down.
function Scene:movers(player, actors, camera, time, shadow)
    local renderer = self.renderer
    if self.world.vehicles then self.world.vehicles:draw(renderer, camera, shadow, self.lod, self.graphics and self.graphics.grime) end
    if self.machines then self.machines:draw(renderer) end
    -- No snow stays on what somebody carries or has just laid down.
    renderer:weathered(-1, 0, 0)
    if self.belongings then self.belongings:draw(renderer, self.world, camera, self.interior) end
    if self.world.litters then self.world.litters:draw(renderer, camera, self.lod) end
    for id, avatar in pairs(self.avatars) do
        if id ~= self.hidden and (shadow or id ~= player.id or not camera.inside)
            and (not self.interior or self.interior:visible(actors[id])) then
            local actor = actors[id]
            local distance = math.sqrt((actor.x - camera.eye.x)^2 + (actor.z - camera.eye.z)^2)
            distance = math.max(distance, camera.coarse or 0)
            local owner = id == player.id and not shadow and not camera.reflected and not camera.overview
            avatar:draw(renderer, actor, time, distance / (self.lod or 1), owner)
        end
    end
    local climate = self.world.environment or self.style.preview
    if climate and self.fixtures and self.fixtures.people then
        self.fixtures:people(renderer, camera, climate, self.avatars)
    end
    renderer:weathered(0, 0, 0)
end

function Scene:draw(player, actors, camera, time, shadow)
    self:scenery(player, camera, shadow)
    self:movers(player, actors, camera, time, shadow)
end

-- The mirrored camera also sees the local player's body in first person.
local function mirrored(camera, plane)
    local function reflect(point)
        return {x = point.x, y = 2 * plane - point.y, z = point.z}
    end
    return {eye = reflect(camera.eye), target = reflect(camera.target), yaw = camera.yaw,
            centerX = camera.centerX, reflected = true, free = camera.free, roll = camera.roll and -camera.roll}
end

-- The camera behind the wall that looks through the glass. Its image is mirrored left to right.
local function behind(glass, camera)
    local nx, nz = glass.nx, glass.nz
    local function reflect(point, distance)
        return {x = point.x - 2 * distance * nx, y = point.y, z = point.z - 2 * distance * nz}
    end
    local eye, target = camera.eye, camera.target
    local ahead = (target.x - eye.x) * nx + (target.z - eye.z) * nz
    local result = {eye = reflect(eye, glass.depth), target = reflect(target, glass.depth + ahead), reflected = true}
    result.yaw = math.atan2(result.target.x - result.eye.x, result.eye.z - result.target.z)
    result.roll, result.free = camera.roll and -camera.roll, camera.free
    return result
end

-- The player's own choice, and what the camera adds to it at speed.
function Scene:fov()
    if self.photoCamera then return self.photoCamera.field or self.photoCamera.fov end
    return math.min(100, (self.graphics and self.graphics.fov or self.style.fov) + (self.widen or 0))
end

-- Tell the camera how much room the picture needs in front of a wall.
function Scene:fit(camera)
    local width, height = window.size()
    camera:fit(self:fov(), width / math.max(height, 1))
end

-- Only a mirror nearby costs a pass. It takes the place of the wet street for that frame.
function Scene:mirror(player, actors, camera, time, climate, widest)
    if not self.mirrors or not self.renderer.beginGlass or camera.overview or camera.centerX then return false end
    local width, height = window.size()
    local glass = self.mirrors:update(self.world, self.objects.nearby, camera, self:fov(), width / height, time)
    if not glass then return false end
    local view = behind(glass, camera)
    if not self.renderer:beginGlass(glass, view, self:fov(), widest, climate and climate.seconds or time,
                                    self.horizon and self.horizon.farPlane or self.style.farPlane) then return false end
    self:contents(player, actors, view, time, climate)
    self.renderer:endReflection()
    return true
end

function Scene:reflections(player, actors, camera, time, climate)
    if self.graphics and not self.graphics.reflections then return end
    local widest = self.graphics and self.graphics.mirror or 640
    if self:mirror(player, actors, camera, time, climate, widest) then return end
    local water = self.style.scenery.reflection
    local plane = water and water(self.world, camera.free and camera.eye or player, climate)
    if plane and self.renderer:beginReflection(plane, widest) then
        self:colorPass(player, actors, mirrored(camera, plane), time, climate)
        self.renderer:endReflection()
    end
end

function Scene:colorPass(player, actors, camera, time, climate)
    local renderer, style = self.renderer, self.style
    local eye, target = camera.eye, camera.target
    renderer:begin(eye.x, eye.y, eye.z, target.x, target.y, target.z, self:fov(), style.sky, style.horizon,
                   self.world.environment and climate.seconds or time, self.horizon and self.horizon.farPlane or style.farPlane,
                   camera.centerX, camera.free and camera or nil)
    self:contents(player, actors, camera, time, climate)
end

function Scene:contents(player, actors, camera, time, climate)
    local renderer = self.renderer
    self:draw(player, actors, camera, time, false)
    if self.fixtures then self.fixtures:draw(renderer, camera, self.objects, climate, self.avatars, self.graphics, self.world) end
    renderer:halos()
end

-- A published footprint keeps the same cells through mesh detail changes. Vehicle lights stay live.
function Scene:lights(climate)
    local scenery, tiles, renderer = self.style.scenery, self.tiles, self.renderer
    if not scenery.lights then return end
    local fixed = scenery.fixedLights and tiles.synchronized
    local power = climate and climate.lamps
    if fixed and self.lightTiles == tiles.loaded and self.lightPower == power then
        renderer:useFixtures()
        return
    end
    scenery.lights(renderer, tiles.loaded, climate)
    if fixed then
        renderer:saveFixtures()
        self.lightTiles, self.lightPower = tiles.loaded, power
    end
end

-- Distant plants are pictures of the near ones. Take them once, ahead of the first frame that shows a horizon.
function Scene:portray()
    local portraits = self.style.scenery.portraits
    if not portraits or self.portrayed then return end
    self.portrayed = true
    self.renderer:portraits(portraits())
end

-- Chimneys and drains only change with the loaded tiles.
function Scene:steam()
    local plumes, tiles = self.style.scenery.plumes, self.tiles
    if not plumes or not tiles.synchronized or self.steamTiles == tiles.loaded then return end
    self.steamTiles = tiles.loaded
    self.renderer:steam(plumes(tiles.loaded))
end

function Scene:render(player, actors, camera, time, guides)
    camera = self.photoCamera or camera
    time = self.still and self.still.time or time
    local point = camera.free and camera.eye or player
    local renderer, style = self.renderer, self.style
    local climate = self.world.environment or style.preview
    local distant = self.graphics and self.graphics.fronts or false
    self.widen = camera.widen
    window.begin()
    local sun = climate and climate.light or style.sun
    if climate then
        local solar = climate.sun
        renderer:atmosphere(solar[1], solar[2], solar[3], climate.lamps, unpack(climate.weather))
        if climate.moon then
            local x, y, z = unpack(climate.moon)
            local milky = style.milkyWay and self.graphics and self.graphics.milkyway
            renderer:moon(x, y, z, climate.moonlight, milky and style.milkyWay(climate, point.x, point.z) or 0)
        end
        renderer:snow(climate.snow or 0)
        local mood = style.mood and self.graphics and self.graphics.moods and style.mood(climate)
        if mood then renderer:mood(mood) end
        if climate.cells and style.fronts then
            renderer:fronts(climate.base, style.fronts(climate, camera.eye.x, camera.eye.z), distant)
            if distant and self.graphics.rainbow then renderer:rainbow(style.rainbow(climate)) end
        end
        if style.lightning then renderer:lightning(style.lightning(climate, point.x, point.z, self.graphics and self.graphics.dim)) end
    end
    local distance = camera.sight or (self.horizon and self.horizon:visibility(self.tiles.now)) or self.sight or 3140
    if distance ~= self.appliedSight then
        renderer:sight(distance)
        self.appliedSight = distance
    end
    if climate and style.look then
        local look = style.look(climate, point.x, point.z, camera)
        look.exposure = (1 + look.exposure) * (camera.gain or 1) - 1
        renderer:grade(look)
    end
    if self.moorings then self.moorings:update(climate, camera.eye, 48 * (self.tiles.radius or 0), self.lod or 1) end
    self:lights(climate)
    if self.interior then self.interior:lights(renderer) end
    self:steam()
    if self.heat and self.graphics and self.graphics.heat and not camera.overview then
        self.heat:update(renderer, self.world, self.tiles.loaded, player, camera, time)
    end
    self:portray()
    if self.marks and self.graphics and self.graphics.film.tracks then
        self.marks:update(renderer, self.world, actors, self.avatars, camera.eye, time)
    end
    if self.wake and self.graphics and self.graphics.film.steam then
        self.wake:update(renderer, self.world, actors, self.avatars, camera.eye, time, distant)
    end
    if self.lawns and self.graphics and self.graphics.grass then
        self.lawns:update(renderer, self.world.grid, camera.eye)
        if self.trodden then self.trodden:update(renderer, self.world, actors, self.avatars, camera.eye) end
    end
    if self.wakes and self.graphics and self.graphics.wakes then
        self.wakes:update(renderer, self.world, actors, self.avatars, camera.eye, climate and climate.seconds or time)
    end
    if self.horizon and self.skyline ~= self.horizon.lamps then
        self.skyline = self.horizon.lamps
        renderer:skyline(self.skyline)
    end
    if self.world.vehicles then self.world.vehicles:lights(renderer, self.graphics and self.graphics.dim) end
    if climate and style.scenery.beacon then style.scenery.beacon(renderer, player, climate) end
    if camera.lamp then camera.lamp(renderer) end
    self.shadows:movers(self, player, actors, camera, time)
    renderer:illuminate(point.x, camera.eye.y, point.z)
    self.shadows:draw(self, player, actors, camera, sun, time)
    self:reflections(player, actors, camera, time, climate)
    for id, avatar in pairs(self.avatars) do
        if id ~= self.hidden and avatar.contacts and (not self.interior or self.interior:visible(actors[id])) then
            avatar:contacts(renderer, camera.eye)
        end
    end
    if self.fixtures and self.fixtures.contacts then self.fixtures:contacts(renderer, camera) end
    if self.lens then
        if style.vision then style.vision(renderer, player, time, self.graphics) end
        self.lens:begin(self, camera, player.id, time)
    end
    self:colorPass(player, actors, camera, time, climate)
    if self.wakes and not camera.submerged then self.wakes:draw(renderer, climate and climate.seconds or time) end
    if self.precipitation then self.precipitation:draw(renderer, self.world, camera.eye, climate, camera, self.graphics) end
    if style.scenery.labels then
        overlay.beginSigns(camera.eye.x, camera.eye.y, camera.eye.z, climate and climate.lamps)
        for _, cell in ipairs(self.tiles:view().labels) do
            style.scenery.labels(self.fonts, cell, self.world.open, self.world)
        end
        if self.interior then self.interior:labels(self.fonts) end
        overlay.endSigns()
    end
    if guides then guides() end
    renderer:finish()
    if self.lens then renderer:endEffects() end
end

return Scene
