local Game = require("games.linden")
local Plan = require("games.linden.walkways.plan")
local Levels = require("games.linden.levels")
local Camera = require("engine.client.camera")
local Scene = require("engine.client.scene")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/stege"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lindenholm · Hafenstege", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local time = 0

-- Render the same view with and without the local figure. A blocked camera or missing actor fails both shots.
local function visible(p, actors, view)
    local path = output .. "/stege-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local function frame(inside)
        view.inside = inside
        scene:render(p, actors, view, time)
        assert(window.screenshot(path))
        window.finish()
        local file = assert(io.open(path, "rb"))
        local pixels = file:read("*a")
        file:close()
        assert(os.remove(path))
        return pixels
    end
    local empty, full = frame(true), frame(false)
    assert(#empty == #full and #full > 0)
    local changed = 0
    for i = 2, #full, 4 do
        if math.abs(full:byte(i)-empty:byte(i)) > 12 then changed = changed + 1 end
    end
    assert(changed > #full/4*0.008, "Actor hidden behind a railing")
end

-- Use the real scene, actor and camera without connecting a session or opening an audio device.
local function inspect(site)
    local p, camera = Game.spawn(1, "Nora"), Camera.new()
    local actors, prefix = {p}, output .. "/" .. (site.timber and "west-" or "sued-")
    p.state.look = Templates.codes[site.timber and 2 or 5]
    local function point(x, y, z)
        local a, b = Plan.point(site, x, z)
        return {x = a, y = y, z = b}
    end
    local function capture(name, from, to, fov, hour, inMotion)
        time = time + (inMotion and 1/60 or 1)
        world.environment = Game.environment.preview(hour or 14)
        Style.fov = fov or 58
        scene:update(p, actors, time, true)
        local centre = world.grid:at(Plan.point(site, 0, -site.length/2))
        assert(scene.tiles.loaded[centre.id].cell.walkway == site)
        local motion = scene.avatars[1].motion
        local y = Levels.view(world, p.state.floor):height(p.x, p.z) + (p.state.lift or 0)
        assert(math.abs(motion.ground - y) < 0.001)
        local view
        if from then
            view = {eye = from, target = to, yaw = math.atan2(to.x - from.x, from.z - to.z)}
        else
            camera:place(world, Style.viewpoint(camera, p, scene.avatars[1]))
            assert(camera.inside == camera.first, "Lost ladder camera")
            view = camera
        end
        if inMotion or name == "kamera" then visible(p, actors, view) end
        scene:render(p, actors, view, time)
        local path = prefix .. name .. ".png"
        assert(not window.visible() and window.screenshot(path))
        window.finish()
        local file = assert(io.open(path, "rb"))
        assert(file:read(8) == "\137PNG\r\n\26\n" and file:seek("end") > 20000)
        file:close()
    end
    local h, d = site.height, site.length
    p.x, p.z = Plan.point(site, 0, -d + site.run + Plan.landing/2)
    p.yaw, p.state.floor = site.yaw + math.pi, Plan.level
    capture("profil", point(site.timber and -22 or -24.5, 5.2, -d*0.77), point(0, 2.45, -d/2), 49)
    capture("treppe", point(-1.28, 1.65, -d-5.3), point(0, 2.25, -d + 2.2), 52)
    local function stride(direction)
        local start = direction == 1 and -d-1.6 or -d + site.run + Plan.landing/2
        p.x, p.z = Plan.point(site, 0, start)
        p.state.floor, p.distance = direction == 1 and 0 or Plan.level, 0
        time = time + 1
        for _ = 1, 120 do
            Game.step(world, p, {x = 0, z = site.facing*direction}, 1/60)
            p.distance, time = p.distance + p.speed/60, time + 1/60
            scene:update(p, actors, time)
        end
        local v, y = (p.z - site.z)*site.facing, Levels.view(world, p.state.floor):height(p.x, p.z)
        assert(p.state.floor == Plan.level and p.speed > 1.54 and not p.state.lift)
        capture(direction == 1 and "hinauf" or "hinab", point(-0.95, y+1.79, v+2.35),
            point(0, y+0.65, v), 54, 14, true)
    end
    stride(1)
    stride(-1)
    p.speed = 0
    p.x, p.z = Plan.point(site, 0, -site.deck*0.48)
    capture("steg", point(0.35, h+1.69, -site.deck+1), point(-0.2, h+1.17, -2), 58)
    capture("unterbau", point(-6.3, 1.34, -0.45), point(0, 1.95, -site.bay*1.25), 57)
    capture("abend", point(-5.4, 1.67, 7.5), point(0, h*0.71, -2.35), 52, 21)
    p.x, p.z = Plan.point(site, 0.12, 1.15)
    p.state.floor, p.yaw = 0, site.yaw
    assert(Game.action(world, p, actors, "use"))
    local function climb(y)
        for _ = 1, 520 do
            Game.step(world, p, {x = 0, z = -1}, 1/60)
            if p.state.lift and p.state.lift >= y then return end
        end
        error("Unable to reach the next rung")
    end
    climb(1.34)
    capture("leiter", point(-2.65, 2.04, 2.02), point(0, 2.12, 0.46), 42)
    capture("kamera")
    camera.first = true
    capture("blick")
    climb(h - 0.29)
    capture("ausstieg", point(-1.72, h + 1.29, 2.55), point(0, h + 0.53, 0.36), 44)
    climb(h)
    for _, v in ipairs({0.29, -0.085}) do
        for _ = 1, 120 do
            Game.step(world, p, nil, 1/60)
            assert(p.transfer and not p.transfer.enter)
            if (p.z - site.z)*site.facing <= v then break end
        end
        assert((p.z - site.z)*site.facing <= v)
        capture(v > 0 and "wechsel" or "tritt", point(-2.2, h + 1.44, 1.98), point(0, h + 0.84, 0.1), 46)
    end
    for _ = 1, 120 do
        Game.step(world, p, nil, 1/60)
        if not p.transfer then break end
    end
    assert(not p.state.climb and p.state.floor == Plan.level)
    assert(Game.action(world, p, actors, "use"))
    for _ = 1, 300 do
        Game.step(world, p, {x = 0, z = 1}, 1/60)
        if p.state.lift < h-1.42 then break end
    end
    assert(not p.transfer and p.state.lift < h-1.42, "Unable to descend from the upper landing")
    camera = Camera.new()
    camera.first = true
    capture("abstieg")
    assert(camera.pitch > 0)
end

for _, site in ipairs(Plan.sites) do inspect(site) end
print("PASS harbour walkways | hidden scene, two stairs, two ladders, first and third person")
