-- A mirror on a wall shows the room at the right place and the right way round, and nothing from behind the wall.
local shader = require("engine.client.shader")
local Mirrors = require("engine.client.mirrors")
local Panels = require("engine.client.mirror_panels")
local View = require("engine.client.mirror_view")
local glasses = require("games.linden.scenery.mirrors")
local Picture = require("tests.picture")

local function placed(id, x, z, yaw)
    local c, s = math.cos(yaw), math.sin(yaw)
    return {shape = {id = id}, x = x, y = 1, z = z, yaw = yaw, scale = 1, c = c, s = s}
end

-- Neighbours on one wall share an image, but not across a gap or a corner.
local row = {placed("friseur_spiegel", 0, 0, 0), placed("friseur_spiegel", 1.95, 0, 0),
             placed("friseur_spiegel", 6, 0, 0), placed("friseur_spiegel", 1, 0, math.pi / 2)}
local panels = Panels.collect(row, glasses)
assert(#panels == 3, "The mirrors form the wrong rows")

-- Every corner that the frame of the picture leaves over projects to its edge at most.
local camera = {eye = {x = 0.4, y = 1.7, z = 2.2}, target = {x = 0.1, y = 1.6, z = 1.2}}
local lens = View.lens(camera, 55, 1.6)
for _, panel in ipairs(panels) do
    local view = View.opening(panel, lens)
    if view then
        assert(view.left >= -1.0001 and view.right <= 1.0001 and view.bottom >= -1.0001 and view.top <= 1.0001)
        assert(view.right > view.left and view.top > view.bottom)
    end
end

-- The image comes at once with a new mirror and fades between two in view.
local air = {trace = function() return 1 end}
local both = {placed("friseur_spiegel", -1.5, 0, 0), placed("friseur_spiegel", 1.5, 0.3, 0)}
local mirrors, first, last, jump = Mirrors.new(glasses), nil, nil, 0
for step = 0, 120 do
    local x = -1.5 + 3 * step / 120
    local view = mirrors:update(air, both, {eye = {x = x, y = 1.7, z = 3}, target = {x = x, y = 1.7, z = 2}}, 55, 1.6, step / 60)
    if step == 0 then
        first = view.panel.key
        assert(view.share == 1, "A new mirror hesitates")
    end
    local now = view and {key = view.panel.key, share = view.share} or {share = 0}
    if last then
        jump = math.max(jump, last.key == now.key and math.abs(last.share - now.share) or math.max(last.share, now.share))
    end
    last = now
end
assert(last.share == 1 and last.key ~= first, "The nearer mirror stays blank")
assert(jump < 0.2, "The image jumps between two mirrors")
local wall = {trace = function() return 0.5 end}
assert(not Mirrors.new(glasses):update(wall, both, {eye = {x = 0, y = 1.7, z = 3}, target = {x = 0, y = 1.7, z = 2}}, 55, 1.6, 0),
       "A mirror behind a wall costs an image")

window.open(560, 420, "Looking glass test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP looking_glass | the reference renderer keeps the painted mirror")
    return
end
renderer:film({hdr = true, polish = true})

local function mesh(build)
    local geometry = Geometry.new()
    build(geometry)
    geometry:upload()
    return geometry
end

-- Red stands to the left of the viewer and blue to the right, both behind them. Green waits behind the wall.
local room = mesh(function(g)
    g:box(0, -0.05, 0, 12, 0.1, 12, 0x707070)
    g:box(-1.2, 1.5, 4, 1.2, 3, 0.2, 0xd01810)
    g:box(1.2, 1.5, 4, 1.2, 3, 0.2, 0x1830d0)
    g:box(0, 1.5, -0.6, 6, 3, 0.2, 0x10c020)
end)
local mirror = StaticModel.new("assets/objects/mode_haus_spiegel/model.glb")
local eye, target = {x = 0.05, y = 1.4, z = 2}, {x = 0, y = 1.25, z = 0}
local hung = {shape = {id = "mode_haus_spiegel"}, x = 0, y = 0, z = 0, yaw = 0, scale = 1, c = 1, s = 0}

local function contents()
    renderer:draw(room, 0, 0, 0, 0, 0, 0)
    renderer:objects(mirror, 0, {0, 0, 0, 0, 1}, false)
    renderer:submit()
end

local function reflect(point, glass)
    local away = point.x * glass.nx + point.z * glass.nz - glass.panel.plane
    return {x = point.x - 2 * away * glass.nx, y = point.y, z = point.z - 2 * away * glass.nz}
end

local function shot(shown)
    renderer:atmosphere(0.2, 0.7, 0.7, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginLayer(0, 0, 1, 0, 0.2, 0.7, 0.7, 40)
    contents()
    renderer:endShadow()
    if shown then
        local glass = Mirrors.new(glasses):update(air, {hung}, {eye = eye, target = target}, 50, 560 / 420, 0)
        assert(renderer:beginGlass(glass, {eye = reflect(eye, glass), target = reflect(target, glass)}, 50, 1280, 0, 7000))
        contents()
        renderer:endReflection()
    end
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye.x, eye.y, eye.z, target.x, target.y, target.z, 50, 0x4888ba, 0xeecf8a, 0, 7000)
    contents()
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local painted, image = shot(false), shot(true)
local left, right = Picture.tone(image, 0.40, 0.5), Picture.tone(image, 0.60, 0.5)
local empty = Picture.tone(painted, 0.40, 0.5)
print(("the mirror shows %d %d %d on the left and %d %d %d on the right, painted %d %d %d"):format(
    left[1], left[2], left[3], right[1], right[2], right[3], empty[1], empty[2], empty[3]))
assert(left[1] > 1.6 * left[3] and left[1] > 1.6 * left[2], "The left side does not show the red wall")
assert(right[3] > 1.3 * right[1] and right[3] > 1.3 * right[2], "The right side does not show the blue wall")
local largest = 0
for _, u in ipairs({0.04, 0.96}) do
    local a, b = Picture.tone(painted, u, 0.5), Picture.tone(image, u, 0.5)
    for i = 1, 3 do largest = math.max(largest, math.abs(a[i] - b[i])) end
end
assert(largest <= 1, "The image leaks past the frame")
print("PASS looking_glass")
