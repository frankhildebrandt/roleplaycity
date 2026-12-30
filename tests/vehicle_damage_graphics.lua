local Damage = require("games.linden.vehicles.damage")
local Collision = require("games.linden.vehicles.collision")
local Zones = require("games.linden.vehicles.damage.zones")
local Stage = require("games.linden.vehicles.workshop.stage")
local render = require("games.linden.vehicles.render")
local models = require("games.linden.vehicles.catalog")
local label = require("games.linden.ui.panel").label
local camera = {eye = {x = 0, y = 1, z = -6}, yaw = 0, overview = true}
local yaw = {[Zones.front] = -0.64, [Zones.rear] = 2.52, [Zones.left] = -1.32, [Zones.right] = 1.32, [Zones.roof] = -0.9}
assert(os.ensureDirectory("build"))
window.open(1520, 960, "Lindenholm · Unfallschäden", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1536, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local width, height = window.size()

-- Each tile uses the original workshop shell, wheels and lighting on a separate local car.
local function tile(index, columns, rows, kind, zone, amount, caption, damage)
    local s = models[kind]
    local stage = Stage.new({id = kind, kind = kind, model = 1, spec = s, code = "000000", roof = 0})
    local car = stage.car
    car.yaw = yaw[zone]
    car.dents, car.damage = zone*amount, damage or amount/15
    if s.cycle then
        car.steer, car.wheel = 0.12, -0.37
        if zone == Zones.front then car.yaw = -0.83 end
        if zone == Zones.rear then car.yaw = 2.26 end
    end
    local w, h = width/columns, height/rows
    local x, y = ((index-1)%columns+0.5)*w, (math.floor((index-1)/columns)+0.5)*h
    local size, target = s.extent, s.height*0.49
    local reach = size*height/w*1.1
    local distance = math.max(reach, s.height*height/h*0.75)/math.tan(math.rad(13)) + size*0.62
    local floor = Geometry.new()
    local radius = size*(s.cycle and 1.03 or 1.09)
    floor:tube(0,-0.072,0, 0,-0.005,0, radius,radius,64,0x697f80)
    floor:upload()
    local function draw(shadow)
        render(stage, renderer, camera, shadow)
        Damage.draw(renderer, car, 0, 0, shadow and 1 or 0, shadow)
    end
    renderer:beginShadow(0,0, -0.35,0.82,-0.61, size*1.35,target,size*2.7)
    draw(true)
    renderer:endShadow()
    overlay.clip(math.floor(x-w/2), math.floor(y-h/2), math.ceil(w), math.ceil(h))
    renderer:studio(distance, target, 26, x, y-0.075*h, true, -0.19)
    renderer:draw(floor, 0,0,0, 0,0,0)
    draw(false)
    renderer:finish()
    label(font, caption or s.name, x, y+h/2-23, 19, 0xfff9ee, w-20, "center")
    overlay.unclip()
end

local function sheet(name, samples, columns)
    window.begin()
    overlay.clear(0x10232b)
    overlay.glow(width/2, height*0.41, width*0.84, height*0.83, 0x84a8a2)
    renderer:atmosphere(-0.52,0.68,-0.49, 0,0,0,0,0)
    for i, sample in ipairs(samples) do
        tile(i, columns, math.ceil(#samples/columns), unpack(sample))
    end
    assert(window.screenshot("build/damage-" .. name .. ".png"))
    window.finish()
end

-- Each row shows both participants in a single perpendicular collision at 72 km/h.
local function collision(samples, first, second, mass, otherMass)
    local a = {x = 0, y = 0, z = 0, yaw = 0, speed = 20, spec = models[first]}
    local b = {x = 0, y = 0, z = -a.spec.halfLength-models[second].halfWidth, yaw = math.pi/2,
               speed = 0, spec = models[second]}
    local fleet = {list = {a, b}, world = {grid = {edge = 64}}}
    local blocked, hit = Collision.blocked(fleet, a, 0, 0, -0.01, 0)
    assert(blocked and hit.other == b and Damage.impact(a, hit, a.speed, mass, otherMass))
    local function add(car, kind, zone, name)
        local caption = ("%s · %s · %.1f %%"):format(car.spec.name, name, 100*car.damage)
        samples[#samples+1] = {kind, zone, Zones.read(car.dents, zone), caption:gsub("%.", ","), car.damage}
    end
    add(a, first, Zones.front, "Front")
    add(b, second, Zones.left, "links")
end

local front, rear, left, right = Zones.front, Zones.rear, Zones.left, Zones.right
sheet("front", {
    {1, front, 0, "Intakt"}, {1, front, 1, "Lackschaden"},
    {1, front, 6, "Blech und Scheinwerfer"}, {1, front, 15, "Totalschaden"},
}, 2)
sheet("seiten", {
    {2, front, 15, "Kleinwagen · Front"}, {3, rear, 15, "Limousine · Heck"},
    {9, left, 15, "Linienbus · links"}, {10, right, 15, "Roadster · rechts"},
}, 2)
sheet("dach", {
    {1, Zones.roof, 8, "Dach · leicht"}, {1, Zones.roof, 15, "Dach · schwer"},
    {3, Zones.roof, 15}, {16, front, 15, "Kliffwerk Orkan · Front"},
}, 2)
sheet("zweiraeder", {{12,front,15}, {13,left,15}, {14,rear,15}, {15,front,15}}, 2)
local participants = {}
collision(participants, 10, 3, 1260, 1860)
collision(participants, 1, 8, 1190, 6480)
sheet("quertreffer", participants, 2)
if arg[3] == "all" then
    for _, face in ipairs({front, rear, left, right}) do
        local samples = {}
        for kind = 1, #models do samples[kind] = {kind, face, 15} end
        sheet("flotte-" .. face, samples, 4)
    end
end
-- A crash builds the folded body while the game runs on, so it has to fit into a frame.
local slowest, worst = 0, nil
for kind, s in ipairs(models) do
    if not s.cycle then
        local stage = Stage.new({id = kind, kind = kind, model = 1, spec = s, code = "000000", roof = 0})
        render(stage, {draw = function() end, weathered = function() end, contact = function() end}, camera, true)
        stage.car.dents, stage.car.damage = 0xfffff, 1
        local start = clock.now()
        render(stage, {draw = function() end, weathered = function() end, contact = function() end}, camera, true)
        local took = clock.now() - start
        if took > slowest then slowest, worst = took, s.name end
    end
end
print(("Crash | slowest folded body: %s in %.1f ms"):format(worst, slowest * 1000))
print("PASS vehicle damage graphics | severity, faces, wheels and original workshop bodies")
