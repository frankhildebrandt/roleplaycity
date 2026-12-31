local Scenes = require("tests.render_scenes")
local Scene = require("engine.client.scene")
local Shadows = require("engine.client.shadows")
local Picture = require("tests.picture")
local Changes = require("tests.surface_changes")
local Options = require("games.linden.settings.options")
local output = arg[3] or "build/mikrodetails"
local time = 12
local variants = {
    {name="tag", hour=15, wet=0},
    {name="nass", hour=15, wet=1},
    {name="nacht", hour=22, wet=0},
    {name="nachtnass", hour=22, wet=1},
}

-- Select complete names before opening a window, so a typo cannot leave a partial series.
local function pick(list, filter)
    if not filter or filter == "all" then return list end
    local names, picked = {}, {}
    for _, item in ipairs(list) do names[item.name] = item end
    for name in (filter .. ","):gmatch("(.-),") do
        assert(name ~= "", "Empty microdetail selection")
        picked[#picked+1] = assert(names[name], "Unknown or duplicate microdetail selection: " .. name)
        names[name] = nil
    end
    return picked
end

-- Keep both camera lists intact when selecting individual views across sets.
local function selectViews(filter)
    local outdoors = require("tests.microdetails_views")
    local shops = require("tests.microdetails_shops")
    if filter == "outdoors" then return outdoors end
    if filter == "shops" then return shops end
    local views = {unpack(outdoors)}
    for _, view in ipairs(shops) do views[#views+1] = view end
    return pick(views, filter)
end

local views = selectViews(arg[4])
variants = pick(variants, arg[5])
assert(#views > 0 and #variants > 0, "Empty microdetail selection")
assert(not arg[6], "Usage: check3d microdetails [folder [views [variants]]]")

local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
assert(os.ensureDirectory(output))
window.open(960, 600, "Lindenholm · Mikrodetails", true)
Scenes.resize(1440, 900)
local width, height = window.renderSize()
assert(not window.visible() and width == 1440 and height == 900)
print("Microdetails", window.backend and window.backend() or "gl", width, height, output)

local scene = Scene.new(world, require("games.linden.client"), require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, 3)
values.antialias, values.scale = 3, 3
values.iris, values.motion, values.focus, values.transition, values.heat = 1, 1, 1, 1, 1
scene:configure(Options.graphics(values))

-- A large jump must finish both the near tiles and their matching horizon before shadows are baked.
local function stream(focus)
    local tiles = scene.tiles
    for _ = 1, 6 do
        scene:update(focus, {}, time, true)
        if tiles.synchronized and #tiles.queue == 0 and not tiles.pending and not scene.horizon.required then
            local tile = tiles.loaded[world.grid:at(focus.tx, focus.tz).id]
            assert(tile and tile.detail == 0, "Missing near detail: " .. focus.name)
            return
        end
    end
    error("Streaming did not settle: " .. focus.name)
end

-- Shift the probe as a whole, keeping the eye height and the aim of the saved still.
local function camera(view, step)
    local x, z, tx, tz = view.x, view.z, view.tx, view.tz
    local dx, dz = 0.00005*step, 0.00004*step
    return {
        eye = {x=x+dx, y=world:height(x, z)+1.62, z=z+dz},
        target = {x=tx+dx, y=world:height(tx, tz)+view.h, z=tz+dz},
        yaw = math.atan2(tx-x, z-tz),
    }
end

-- Check the same submillimetre movement and limit as the island traces.
local function flicker(view, name)
    local changes = Changes.new(width, height)
    for i = 0, 7 do
        scene:render(view, {}, camera(view, i), time)
        changes:sample(Picture.take(output).pixels)
    end
    local unstable = changes:count()
    print(("Flicker %s: %d / %d pixels, peak %d"):format(name, unstable, width*height, changes.peak))
    assert(changes.peak > 0 and unstable < width*height/10000, "Unstable or empty image: " .. name)
end

-- Reset distance-based mesh and shadow caches so a single view matches the same view in a series.
local function capture(view)
    local x, z = view.x, view.z
    assert(not world:blocked(x, z, Game.radius) and not world.vehicles:blocked(x, z, Game.radius), view.name .. " blocked")
    local still = camera(view, 0)
    scene:replace(world)
    scene.graphics.fov = view.fov
    for _, variant in ipairs(variants) do
        local name = view.name .. "-" .. variant.name
        scene.shadows = Shadows.new(scene.graphics.shadowSize)
        world.environment = Game.environment.preview(variant.hour, time, {0.17, 0, 0.035, variant.wet, 0})
        stream(view)
        Scenes.settle({render = function()
            scene:render(view, {}, still, time)
            window.finish()
        end})
        assert(scene.lightTiles == scene.tiles.loaded and scene.lightPower == world.environment.lamps, name)
        scene:render(view, {}, still, time)
        assert(window.screenshot(output .. "/" .. name .. ".png"))
        window.finish()
        flicker(view, name)
        print("PASS " .. name)
        io.flush()
    end
end

for _, view in ipairs(views) do capture(view) end
