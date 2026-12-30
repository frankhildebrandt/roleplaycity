-- Fix camera, weather, doors and shadows while one complete set of street meshes changes.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local style = setmetatable({fov = 63}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/lod"
assert(os.ensureDirectory(output))
window.open(960, 600, "Lindenholm · Detailwechsel", true)
window.limit(0)
assert(not window.visible())
local fonts = require("engine.client.fonts").new()
local scene = Scene.new(world, style, fonts)
local player = Game.spawn(1, "Gast")
local graphics = Options.graphics(Options.read())
graphics.motion, graphics.rays, graphics.lod = 0, 0, 0.75
-- Mirror images come from the frame before and would mix two steps of a fade. The eye keeps adapting between them.
graphics.film.bloom, graphics.film.shafts, graphics.film.mirrors, graphics.reflections = false, false, false, false
graphics.film.iris = false
scene:configure(graphics)
world.environment = Game.environment.preview(14)
player.x, player.z = 3124, -2094
local camera = {
    eye = {x = player.x, y = world:height(player.x, player.z) + 8.5, z = player.z},
    target = {x = 3172, y = world:height(3172, -2108) + 1.8, z = -2108},
    yaw = math.atan2(48, 14),
}
scene:update(player, {}, 2, true)
local tiles = scene.tiles
assert(not next(tiles.fades))
tiles:setQuality(graphics.range, graphics.detail, 1.5)
tiles:update(player, 10)
assert(next(tiles.fades) and #tiles.queue == 0)
local start = tiles.now

local function capture(step)
    tiles.now = start + step * graphics.transition
    local path = output .. "/lod.raw"
    scene:render(player, {}, camera, 2)
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(path))
    return pixels
end

local function difference(a, b)
    local changed = 0
    for i = 1, #a, 4 do
        local r, g, blue = a:byte(i, i+2)
        local x, y, z = b:byte(i, i+2)
        if math.max(math.abs(r-x), math.abs(g-y), math.abs(blue-z)) > 28 then changed = changed+1 end
    end
    return changed
end

-- Project only pixels with visible endpoint changes. Antialiasing can blend both endpoints.
local function progress(first, last, frame)
    local count, sum = 0, 0
    for i = 1, #frame, 4 do
        local r, g, b = first:byte(i, i+2)
        local x, y, z = last:byte(i, i+2)
        local dx, dy, dz = x - r, y - g, z - b
        if math.max(math.abs(dx), math.abs(dy), math.abs(dz)) > 28 then
            local u, v, w = frame:byte(i, i+2)
            local t = (dx * (u-r) + dy * (v-g) + dz * (w-b)) / (dx*dx + dy*dy + dz*dz)
            sum, count = sum + math.min(1, math.max(0, t)), count + 1
        end
    end
    return sum / count
end

local function check(name)
    local first = capture(0)
    local frames = {}
    local steps = {0.25, 0.5, 0.75}
    for _, step in ipairs(steps) do frames[step] = capture(step) end
    local last = capture(1)
    local total = difference(first, last)
    print(("LOD %s: %d changed pixels"):format(name, total))
    assert(total > 100)
    for _, step in ipairs(steps) do
        local frame = frames[step]
        local fraction = step * step * (3 - 2*step)
        local actual = progress(first, last, frame)
        print(("LOD %.2f: %.3f of pixels changed"):format(step, actual))
        assert(math.abs(actual - fraction) < 0.12)
    end
    return last
end

local last = check("terrain")
tiles.transition = 0
tiles:update(player, 10)
assert(not next(tiles.fades))
assert(difference(capture(1), last) <= 5, "Visible pop at transition end")

-- Hold the physical camera still while crossing both thresholds with a virtual eye.
local model = StaticModel.new("assets/objects/eigenheim_strandkiefer/model.glb")
local batches = ObjectGroups.new()
local eye = camera.eye
eye.y, camera.target.y = eye.y + 38, camera.target.y + 38
local slots = {}
for i = -1, 1 do
    slots[#slots+1] = batches:add(1, 2, -1, 0, 0, 4, 100, i == 0 and 16 or 24, 56,
        eye.x + 10 + i * 1.6, eye.y - 5.2, eye.z - 3 + i * 5.3, -1.32, 1)
end
batches:select(slots)
batches:bind(1, model)
local distance = 12
function scene.objects:draw(renderer, view, shadow)
    if shadow or view.reflected then return end
    batches:collect(0, distance, 0, -1, -1, false, tiles.now, graphics.transition)
    assert(renderer:group(batches) == 0)
end
local high = capture(0)
distance = 19
assert(difference(capture(0), high) <= 5, "Jump on starting object fade")
local half = capture(0.5)
distance = 12
assert(difference(half, capture(0.5)) <= 5, "Reversal changed visible pixels")
assert(difference(high, capture(1.05)) <= 5, "Reversal did not end in the original pose")
distance, start = 19, tiles.now
capture(0)
local low = check("objects")
assert(difference(low, capture(1.05)) <= 5, "Visible pop on completing object fade")

local settings = require("games.linden.settings").new({name = "Gast", hidden = true}, fonts)
local function panel(page, row, name, preset)
    settings:open(page)
    if preset then require("games.linden.settings.presets").apply(settings.draft, preset) end
    settings.row = row
    window.begin()
    overlay.clear(0x243b42)
    settings:render(scene.lens ~= nil)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end
panel(1, 4, "detaildistanz")
panel(1, 1, "ultra", 4)
panel(4, 6, "material", 4)
panel(3, 10, "schatten", 4)
local function resize(width, height)
    window.resize(width, height)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x243b42)
        window.finish()
    end
end

resize(560, 420)
panel(2, 7, "uebergang")
panel(1, 4, "detaildistanz-klein")
panel(1, 1, "ultra-klein", 4)
panel(4, 6, "material-klein", 4)
panel(3, 8, "glas-klein", 4)
resize(1280, 720)
panel(3, 6, "belichtung", 4)
resize(1440, 900)
panel(1, 1, "ultra-gross", 4)
panel(3, 3, "licht-gross", 4)
resize(1600, 1200)
panel(3, 10, "licht-voll", 4)
