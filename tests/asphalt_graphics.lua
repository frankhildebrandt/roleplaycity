local Game = require("games.linden")
local Plan = require("games.linden.places.asphalt.plan")
local Bench = require("tests.bench_objects")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/asphalt/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lindenholm am Osttor", true)
window.limit(0)
local scene = require("engine.client.scene").new(world, Style, require("engine.client.fonts").new())
local player, time = Game.spawn(1, "Mira"), 0
local views = {}

-- Use the complete streamed island, including the normal visibility and light selection.
local function survey(site)
    local actors, id = {}, site.target.id
    local base = world:height(site.x, site.z)
    local function shot(name, x, d, tx, ty, td, fov, hour, height)
        local u, v = Plan.point(site, x, d)
        local a, b = Plan.point(site, tx, td)
        local eye = {x = u, y = world:height(u, v)+(height or 1.65), z = v}
        local camera = {eye = eye, target = {x = a, y = base+ty, z = b}, yaw = math.atan2(a-u, v-b)}
        assert(height or not world:blocked(u, v, Game.radius), name .. " camera blocked")
        player.x, player.z = u, v
        Style.fov = fov
        world.environment = Game.environment.preview(hour or 14)
        time = time+2
        scene:update(player, actors, time, true)
        for key, actor in pairs(actors) do
            for i = 1, 16 do scene.avatars[key]:animate(actor, time+i/10, actors, world) end
        end
        local measure = Bench.measure(scene)
        scene:render(player, actors, camera, time+1.6)
        local stats = measure()
        local label = id .. "-" .. name
        assert(not window.visible() and window.screenshot(output .. "/" .. label .. ".png"))
        window.finish()
        print(("%-25s LOD %d/%d/%d   %d batches   %d triangles"):format(
            label, stats.lod[1], stats.lod[2], stats.lod[3], stats.batches, stats.triangles))
    end
    local function guest(x, d, template, seat, yaw)
        local key = #actors+1
        local actor = Game.spawn(key, "Gast " .. key)
        actor.x, actor.z = Plan.point(site, x, d)
        actor.state.look, actor.yaw = assert(Templates.codes[template]), math.rad(site.yaw+(yaw or 0))
        assert(not world:blocked(actor.x, actor.z, Game.radius), ("Guest at %.2f / %.2f"):format(x, d))
        actors[key] = actor
        if seat then
            local action, selected = Game.interaction(world, actor, actors)
            assert(action == "sit" and selected.object.shape.id == seat, seat)
            assert(Game.action(world, actor, actors, "use") and actor.state.sitting)
        end
    end
    local left = id == "betonbucht" or id == "spruehwerft"
    shot("fern", left and -125 or 125, -171, 0, 3.2, 10, 9, 15, 52)
    shot("anreise", 0, -site.setback, 0, 2.8, 6, 62, 15)
    views[id](shot, guest)
end

function views.gleishaken(shot, guest)
    shot("hof", -10, -13, 0, 3.26, 7, 45, 10, 3)
    shot("ring", 4.2, 4, -.41, 1.56, 10.74, 65)
    shot("training", -1.6, 12.1, -5.18, 1.48, 16.4, 54)
    guest(5.36, 8.78, 3, "bank")
    guest(-5.36, 8.78, 5, "bank")
    guest(.86, 9.84, 6, nil, 90)
    guest(-.86, 9.84, 9, nil, -90)
    shot("abend", .25, 3.12, 0, 1.74, 10.2, 58, 21)
    shot("ecke", 4.56, 4.22, 3.26, 1.31, 9.22, 69, 17)
end

function views.betonbucht(shot, guest)
    shot("park", -16, -10, 0, 1.26, 10, 52, 13, 10)
    shot("rampe", 4.33, 5.27, 13, 1.41, 9.43, 61)
    shot("tribuene", -6.9, 9.33, 1, 2.35, 18.18, 59, 11)
    guest(3.96, 16.61, 3, "asphalt_sitzreihe")
    guest(-3.08, 20.61, 7, "asphalt_sitzreihe")
    guest(-4.84, 18.61, 2, "asphalt_sitzreihe")
    guest(1.43, 9.02, 5, nil, 82)
    shot("abend", 14.74, 6.56, -3, 1.56, 12.52, 62, 20)
    shot("raenge", .67, 15.7, -3.4, 1.61, 19.54, 72)
end

function views.tiefgang(shot, guest)
    shot("treff", 14, -11, 0, 1, 13, 51, 11, 10)
    shot("foto", .84, 10.2, -1.43, 2.2, 23.2, 42, 19)
    shot("grube", 9.84, 8.99, 10.2, -.44, 13.16, 66)
    shot("treppe", 10, 16.15, 10.11, -.57, 11.6, 74)
    guest(-9.83, 18.21, 4, "asphalt_reifensitz")
    guest(-9.83, 22.08, 12, "asphalt_reifensitz")
    shot("pause", -7.52, 16.6, -10.97, 1.13, 20.35, 54)
    shot("abend", -4.68, 5.35, 3.35, 1.52, 18.45, 63, 21)
end

function views.spruehwerft(shot, guest)
    shot("werft", -10.23, -10.7, -.4, 2.61, 8.53, 52, 14, 6.68)
    shot("krake", -.16, 5.12, 0, 2.88, 18.7, 47)
    shot("geruest", 4.9, 1.23, 10.38, 1.48, 9.07, 65)
    shot("oben", 9.61, 8.71, 10.22, 3.28, 14.47, 76)
    guest(-8.68, 12.15, 2, "krankenhaus_hocker")
    guest(9.78, 13.02, 7, nil, -90)
    guest(-5.96, 16.56, 10)
    shot("farben", -8.33, 10.34, -10.61, 1.09, 11.97, 63)
    shot("abend", 3.68, 3.37, .16, 2.39, 15.94, 59, 21)
end

function views.reststrom(shot, guest)
    shot("haus", -12.56, -16.13, 1.6, 4.32, 3.14, 44, 13, 5.2)
    shot("eingang", 3.6, -13.1, 0, 4.97, 1.12, 52, 21)
    shot("durchgang", 4.12, 8.67, 4.92, 1.63, 12.64, 56, 20)
    guest(-2.87, 5.02, 5, "kneipe_barhocker")
    guest(-5.71, 5.17, 7, nil, -90)
    guest(.11, 11.96, 3, "krankenhaus_hocker")
    guest(-.84, 9.79, 2, nil, 158)
    guest(6.48, 6.21, 8, "kneipe_polsterbank")
    guest(-2.47, 15.58, 11, "lichtflut_sofa")
    shot("buehne", 1.88, 3.29, .06, 1.97, 10.11, 54, 21)
    shot("publikum", 1.29, 9.54, -.38, 1.43, 3.68, 78, 20)
    shot("tresen", -1.08, 2.15, -4.69, 1.44, 5.27, 62, 21)
    shot("backstage", 4.83, 13.61, -.59, 1.42, 16.02, 62, 21)
    shot("ablauf", 2.58, 15.26, 2.62, 1.77, 13.05, 54, 21)
end

for _, site in ipairs(Plan) do
    if not arg[4] or site.target.id == arg[4] then survey(site) end
end
