local Game = require("games.linden")
local Bench = require("tests.bench_objects")
local Templates = require("games.linden.editor.templates")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/woodland/views"
local comparison = arg[5]
assert(not comparison or arg[4] == "saege" and (comparison == "referenz" or comparison == "spiel"),
       "Compare saege as referenz or spiel")
assert(os.ensureDirectory(output))
if comparison then
    window.open(840, 540, "Lindenholm · Vergleich", true)
    local wide, high = window.renderSize()
    assert(wide % 840 == 0 and wide / 840 == high / 540, "The reference needs a whole multiple of 840x540")
else
    window.open(1440, 900, "Lindenholm · Westwald", true)
end
window.limit(0)
local scene = require("engine.client.scene").new(world, Style, require("engine.client.fonts").new())
local player, time = Game.spawn(1, "Nele"), 0
local graphics
if comparison == "spiel" then
    graphics = require("tests.film")()
    scene:configure(graphics)
end

-- The six lamp shadows are complete after 30 frames and the grass after 49. Steps of an eighth of
-- a second also give the exposure eight seconds to forget the previous view.
local function settle(actors, camera)
    for _ = 1, 64 do
        scene:render(player, actors, camera, time)
        window.finish()
        time = time + 1/8
    end
end

-- Use the actual island, terrain heights, camera headings and renderer, including distant LODs.
local function set(target)
    local actors, id = {}, 1
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    local base = world:height(target.x, target.z)
    local function point(x, y, z)
        return {x = target.x + c*x - s*z, y = base+y, z = target.z + s*x + c*z}
    end
    local function guest(x, z, model, seat)
        id = id+1
        local actor, pos = Game.spawn(id, Templates.names[model]), point(x, 0, z)
        actor.x, actor.z, actor.yaw = pos.x, pos.z, math.pi-target.yaw
        actor.state.look, actors[id] = Templates.codes[model], actor
        assert(not world:blocked(actor.x, actor.z, Game.radius), actor.name)
        if seat then
            assert(Game.action(world, actor, actors, "use") and actor.state.sitting, actor.name)
            assert(actor.seatObject.shape.id == seat, actor.name)
        end
    end
    local function shot(name, x, z, tx, ty, tz, fov, hour, height)
        local eye, aim = point(x, height or 1.65, z), point(tx, ty, tz)
        if not height then
            eye.y = world:height(eye.x, eye.z) + 1.65
            assert(not world:blocked(eye.x, eye.z, Game.radius), name .. " camera blocked")
        end
        player.x, player.z = eye.x, eye.z
        local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
        Style.fov = fov
        if graphics then graphics.fov = fov end
        world.environment = Game.environment.preview(hour or 14)
        time = time+2
        scene:update(player, actors, time, true)
        for i, visitor in pairs(actors) do
            for frame = 1, 18 do scene.avatars[i]:animate(visitor, time+frame/10, actors, world) end
        end
        if graphics then settle(actors, camera) end
        local result = Bench.measure(scene)
        scene:render(player, actors, camera, time+1.8)
        local stats = result()
        assert(not window.visible() and stats.instances > 0)
        if name == "fern" then assert(stats.lod[3] > 0, target.id) end
        assert(window.screenshot(output .. "/" .. target.id .. "-" .. name .. ".png"))
        window.finish()
        print(("%s %s  %d instances, %d batches, %d triangles · LOD %d/%d/%d"):format(
            target.id, name, stats.instances, stats.batches, stats.triangles, unpack(stats.lod)))
    end
    return shot, guest
end

local views = {}
function views.saege(shot, guest)
    shot("hof", 6, 8, 0, 3.65, -14, 56, 9.5)
    shot("holz", 6.9, -1.6, 10.1, 1, -8.7, 62, 10)
    shot("halle", -1.41, -13.1, 1.92, 1.87, -19.5, 65)
    shot("schicht", 3.1, -3.27, 0, 2.85, -12, 57, 21.5)
    shot("fern", 49, 146, 0, 3, -18, 12, 10, 104)
    guest(-5.41, -24.24, 5, "bank")
    shot("pause", -2.54, -22.74, -5.3, .92, -24.56, 59, 15)
end

function views.rast(shot, guest)
    shot("halt", -.68, 7.39, .87, 1.62, -6.7, 56, 10)
    shot("ausgabe", .56, -2.94, -3.16, 2.04, -8.21, 61, 16)
    shot("bude", -.08, -9.48, -3.69, 1.1, -10.78, 70, 19.2)
    shot("einstieg", 1.15, -4.13, 5.72, 1.31, -7, 65, 16.7)
    shot("bus", 5.6, -3.99, 6.38, 1.15, -8.23, 72, 21)
    shot("fern", 24, 88, 0, 1.2, -7, 11, 12, 68)
    guest(6.23, -8.02, 6, "kneipe_polsterbank")
    guest(6.23, -9.82, 3, "kneipe_polsterbank")
    shot("zuflucht", 5.33, -5.51, 6.52, .97, -9.15, 64, 18.6)
end

function views.wabe(shot, guest)
    shot("hof", 3.2, 6.7, 0, 3.15, -8.02, 53, 10.1)
    shot("verkauf", -.02, -6.32, -2.9, 1.07, -9.67, 55, 11)
    shot("raum", -3.09, -12.42, 1.76, 1.63, -13.64, 69, 13)
    shot("schleuder", 1.87, -12.16, 3.2, 1, -15.22, 59, 15)
    shot("bienen", 7.07, -2.99, 8.86, .94, -6.95, 55, 16)
    shot("garten", -29, 45, 0, 2.45, -8, 21, 12, 18)
    shot("fern", -40, 121, 0, 2.67, -10, 12, 12, 71)
    guest(-2.87, -10.97, 8)
    guest(2.8, -8.12, 2, "inselgut_bank_weiss")
    shot("besuch", .52, -3.23, .04, 1.52, -9.84, 60, 15)
end

function views.farn(shot, guest)
    shot("bogen", .19, -2.72, 0, 3.04, -19.58, 52, 16)
    shot("raenge", 3, 5, 0, .34, -14.9, 54, 14, 18)
    shot("plakat", -.6, -.69, -2.54, 1.27, -3.49, 55, 16)
    shot("kulisse", -2.44, -15.96, 0, 2.14, -23.61, 58, 14)
    shot("buehne", -.52, -23.97, 0, 1.05, -11.4, 67, 14)
    shot("abend", 2.04, -9.62, 0, 2.85, -21.2, 60, 21.5)
    shot("fern", 49, 165, 0, 3.67, -17, 12, 12, 91)
    guest(0, -22, 6)
    guest(1.48, -15.08, 3, "wald_rangbank")
    guest(2.38, -15.44, 2, "wald_rangbank")
    guest(-1.48, -15.08, 10, "wald_rangbank")
    guest(-4.48, -13.27, 8, "wald_rangbank")
    shot("vorstellung", -.926, -9.46, .01, 2.49, -21.15, 59, 20.25)
    shot("publikum", -1.32, -21, .53, 1.16, -14.04, 63, 16)
end

function views.quelle(shot, guest)
    shot("kurpark", -1.32, 9.79, 2.13, 3.64, -10.73, 55, 13)
    shot("eingang", -4, 3.45, -.74, 3.58, -10.22, 56, 10.4)
    shot("aufnahme", .67, -11.31, .06, 1.48, -15.96, 65, 14)
    shot("solebad", -7.847, -13.27, -8.231, 1.21, -17.51, 62, 16)
    shot("saal", 2.655, -19.87, -.56, 1.07, -23.81, 64, 15)
    shot("inhalation", -4.65, -21.52, -9.43, 2.55, -22.27, 64, 13)
    shot("garten", 8.53, -.5, 12.21, 2.3, -9.41, 58, 12)
    shot("wintergarten", 12, -9.62, 12.75, 2.04, -17.95, 67, 12)
    shot("nacht", 3.29, .45, 2.15, 2.97, -9.66, 58, 22)
    shot("fern", -119, 164, 2.88, 3.21, -15.73, 10.5, 12, 171)
    guest(15.137, -14.065, 2, "inselgut_bank")
    guest(10.664, -19.08, 3, "inselgut_bank")
    shot("treffen", 9.81, -13.48, 13.72, 1.21, -16.9, 69, 18)
end

-- Repeat the LOD0 model preview from the same eye. The horizontal angle is 80 degrees at 14:9.
local function compare(shot)
    local detail = graphics and "spiel-detail-" or "detail-"
    for _, light in ipairs({{"tag", 14}, {"nacht", 21.5}}) do
        local name, hour = unpack(light)
        shot(comparison .. "-" .. name, -.06, -12.72, .86, .43, -19.8, 56.686727906, hour)
        shot(detail .. name, .7, -17.2, 2.9, 1.1, -19.8, 50, hour)
    end
end

assert(not arg[4] or views[arg[4]], "Unknown woodland location")
for _, target in ipairs(require("games.linden.places.woodland")) do
    if not arg[4] or target.id == arg[4] then
        local capture = comparison and compare or views[target.id]
        capture(set(target))
    end
end
