local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Scene = require("engine.client.scene")
local Templates = require("games.linden.editor.templates")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/lotsenreihe"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lotsenreihe", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player, actors, time = Game.spawn(1, "Mira"), {}, 0
local loaded = {}

-- Stage a real interaction, so the bed lane and the direction of the seat come from the game.
local function stage(model, position, template)
    local visitor = Game.spawn(2, "Emil")
    visitor.x, visitor.z, visitor.state.look = position.x, position.z, Templates.codes[template]
    assert(not world:blocked(visitor.x, visitor.z, Game.radius), model)
    actors[2] = visitor
    local verb, item = Game.interaction(world, visitor, actors)
    assert(item and (item.object or item.item).shape.id == model, model)
    assert(Game.action(world, visitor, actors, "use"))
    assert(verb == "sit" and visitor.state.sitting or verb == "rest" and visitor.state.bed)
end

-- Camera positions and targets use metres from the centre of each front wall.
local function view(id, offset)
    local origin = assert(Atlas.targets[id]).origin
    local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
    local base = world:height(origin.x, origin.z)
    local function point(x, y, z)
        x = x + (offset or 0)
        return {x = origin.x+c*x+s*z, y = base+y, z = origin.z-s*x+c*z}
    end
    return function(name, x, z, tx, ty, tz, fov, hour, guest)
        local eye, aim = point(x, 1.64, z), point(tx, ty, tz)
        player.x, player.z = eye.x, eye.z
        assert(not world:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
        local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
        actors[2] = nil
        if guest then stage(guest[1], point(guest[2], 0, guest[3]), guest[4]) end
        Style.fov = fov
        world.environment = Game.environment.preview(hour or 14)
        time = time + 2
        scene:update(player, actors, time, true)
        if actors[2] then
            for i = 1, 18 do scene.avatars[2]:animate(actors[2], time+i/10, actors, world) end
        end
        scene:render(player, actors, camera, time+1.8)
        assert(not window.visible() and window.screenshot(output .. "/" .. name .. ".png"))
        window.finish()
        for shape, asset in pairs(scene.objects.cache) do
            if shape.id:match("^lotsen_") then
                assert(asset.model, shape.id)
                loaded[shape.id] = true
            end
        end
    end
end

local row = view("lotsenreihe")
row("lotsenreihe", 6.4, 20.5, 1.58, 2.85, 0, 44, 9)
row("boje-eingang", -.8, 5.2, 0, 1.76, 0, 53, 10)
row("reihe-garten", -4, -28, 1, 2.55, -12, 56, 15)
row("reihe-nacht", -4.25, 12.62, .14, 2.12, -.51, 52, 22)
local kutter = view("lotsenreihe", -8.4)
kutter("kutter-stube", 2.24, -1.32, -1.24, 1.09, -3.48, 69)
kutter("kutter-kombuese", -.94, -4.9, 2.95, 1.24, -4.16, 61)
kutter("kutter-koje", -.74, -7.17, -2.04, .98, -9.27, 65)
kutter("kutter-bad", 1.92, -6.99, 2.749, 1.26, -9.35, 67)
kutter("kutter-terrasse", .664, -13.173, -1.71, 1.032, -12.64, 62, 16)
local boje = view("lotsenreihe")
boje("boje-fruehstueck", .28, -3.91, -2.57, 1.165, -1.984, 60)
boje("boje-wohnen", .42, -4.53, 2.38, 1.1, -1.53, 57, 16, {"lotsen_dreier", 2.408, -1.977, 3})
boje("boje-kueche", -.24, -2.78, -3.15, 1.23, -4.874, 58)
boje("boje-schlafzimmer", 1.03, -7.394, 2.32, .918, -10.26, 56, 22, {"motel_doppelbett", 1.041, -9.693, 6})
boje("boje-lesen", .643, -15.016, 1.85, 1.19, -12.707, 61, 11)
local brise = view("lotsenreihe", 9.2)
brise("brise-schreibtisch", -2.658, -2.915, -.355, 1.187, -1.036, 58)
brise("brise-salon", -.663, -2.848, -2.753, 1.24, -5.108, 67)
brise("brise-tafel", 1.227, -9.955, 2.925, 1.18, -6.139, 62)
brise("brise-schlafen", -.641, -9.197, -3.051, 1.019, -10.609, 64)
brise("brise-dusche", 2.218, -3.296, 3.09, 1.181, -.827, 65)

local twins = view("zwillingshaus")
twins("zwillingshaus", -4, 21, 1.72, 2.53, 0, 45, 14)
twins("fjord-eingang", 1.5, 7.6, 0, 1.9, 0, 52, 16)
twins("zwillinge-garten", 7.3, -33, 2.8, 2.6, -15, 52, 10)
twins("zwillinge-nacht", -2.36, 12.96, 1.12, 1.96, -.4, 57, 22)
local fjord = view("zwillingshaus", -4.5)
fjord("fjord-fenster", -1.35, -7.195, -4.016, 1.157, -2.941, 57)
fjord("fjord-kueche", 1.702, -7.37, 5.662, 1.15, -4.775, 56)
fjord("fjord-wohnen", 3.126, -1.631, -2.529, 1.448, -5.414, 61, 21)
fjord("fjord-bad", -.103, -9.46, -.404, 1.15, -12.622, 64)
fjord("fjord-alkoven", -3.232, -9.611, -4.723, 1.123, -12.409, 63)
fjord("fjord-gaeste", 4.512, -11.484, 5.381, .98, -13.148, 72)
fjord("fjord-segeldach", -1.837, -20.012, -3.26, 1.338, -16.594, 61, 17)
local sund = view("zwillingshaus", 9.3)
sund("sund-musik", -4.011, -1.644, -6.092, 1.195, -3.712, 62)
sund("sund-suite", 1.53, -4.985, 4.436, 1.22, -2.748, 62, 11)
sund("sund-bad", -2.764, -3.965, -1.151, 1.162, -1.523, 61)
sund("sund-salon", 1.467, -7.474, 4.484, 1.158, -11.809, 57)
sund("sund-insel", -2.195, -6.627, -5.153, 1.331, -8.923, 61)
sund("sund-studie", -3.164, -13.037, -5.349, 1.164, -11.263, 65)
sund("sund-garten", -2.139, -21.105, -3.517, 1.119, -17.934, 55, 11,
     {"lotsen_deckstuhl", -4.385, -18.835, 5})
for id in pairs(world.objects.library) do
    if id:match("^lotsen_") then assert(loaded[id], id) end
end
print("PASS Lotsenreihe and Zwillingshaus facades, private rooms, furniture, gardens and night lights")
