-- check3d wohnblock <folder> [name] looks at the ground floors of the flats, by day and at night.
local Game = require("games.linden")
local Options = require("games.linden.settings.options")
local Scene = require("engine.client.scene")
local output, pick = arg[3] or "build/wohnblock", arg[4]
local style = setmetatable({fov = 60}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lindenholm · Wohnblöcke", true)
window.limit(0)
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local values = Options.read()
require("games.linden.settings.presets").apply(values, 4)
scene:configure(Options.graphics(values))
local time = 0

-- Eye position and target in metres, then the height of the target above the ground.
local views = {
    eingang = {-144.5, -72, -142.6, -80, 1.9},
    tuer = {-141.6, -77.2, -143, -80.5, 1.5},
    muell = {-135.5, -100.5, -137, -96, 0.9},
    front = {-141, -60, -143, -80, 4},
    hof = {-140.5, -106, -139, -95, 2.0},
    klinik = {-140, -115.5, -143, -95, 4},
    wache = {143, -47.4, 168, -58, 3},
    seite = {113, -104, 125, -93, 2.4},
    strasse = {-26, -139, -13, -146, 3},
    kanal = {58, 30.5, 67, 36, 3},
    flachdach = {-71, 28, -79, 36, 4},
    fern = {-116, -119, -168, -93, 5},
}

local function shot(name, hour)
    local x, z, tx, tz, aim = unpack(views[name])
    local camera = {
        eye = {x = x, y = world:height(x, z) + 1.68, z = z}, target = {x = tx, y = world:height(tx, tz) + aim, z = tz},
        yaw = math.atan2(tx - x, z - tz),
    }
    local player = {id = 0, x = x, z = z}
    world.environment = Game.environment.preview(hour, 12, {0.2, 0, 0.035, 0})
    time = time + 10
    scene:update(player, {}, time, true)
    for _ = 1, 50 do
        time = time + 1 / 30
        scene:render(player, {}, camera, time)
        window.finish()
    end
    scene:render(player, {}, camera, time)
    assert(window.screenshot(("%s/%s-%d.png"):format(output, name, hour)))
    window.finish()
end

for name in pairs(views) do
    if not pick or name:find(pick, 1, true) then
        for _, hour in ipairs({14, 23}) do shot(name, hour) end
        print("PASS " .. name)
    end
end
