-- Views of Highside Cycles at 5 Ravenmere Drive: check3d highside [output] [names]
local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Hoists = require("games.linden.klint.motors.highside.hoists")
local Sites = require("games.linden.klint.motors.sites")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local style = setmetatable({}, {__index = require("games.linden.client")})
local output = arg[3] or "build/highside"
assert(os.ensureDirectory(output))
window.open(1536, 864, "Highside", true)
window.limit(0)
local scene = Scene.new(world, style, require("engine.client.fonts").new())
scene:configure(require("tests.film")())
local time = 0

local site
for _, p in ipairs(Sites) do
    if p.kind == "cycles" then site = p end
end

-- Show both lifts at a share of their way down.
local function lower(phase)
    world.hoists = {}
    for _, p in ipairs(Hoists) do world.open[p.id], world.hoists[p.id] = phase == 1 or nil, phase end
end

-- Places are given in the frame of the yard: x along the street, negative z into the hall.
local function view(name, x, y, z, tx, ty, tz, fov, hour)
    if arg[4] and not ("," .. arg[4] .. ","):find("," .. name .. ",", 1, true) then return end
    local ex, ez = Sites.point(site, x, z)
    local u, w = Sites.point(site, tx, tz)
    local camera = {eye = {x = ex, y = y, z = ez}, target = {x = u, y = ty, z = w}, yaw = math.atan2(u - ex, ez - w)}
    local focus = {id = 0, x = ex, z = ez, state = {floor = 0}}
    time, style.fov = time + 1, fov
    world.environment = Game.environment.preview(hour, nil, {0.64, 0, 0.07, 0.56})
    -- Rooms and lamp shadows arrive over several frames.
    for _ = 1, 80 do
        scene:update(focus, {}, time, true)
        scene:render(focus, {}, camera, time)
        window.finish()
    end
    scene:render(focus, {}, camera, time)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    print(name)
end

view("street", 4, 1.7, 3, -2, 2.4, -14, 68, 11)
view("street_night", 4, 1.7, 3, -2, 2.4, -14, 68, 22)
view("entry", 0, 1.68, -14.6, 1.5, 1.3, -25, 78, 14)
view("shop", 2.2, 1.68, -15.2, 11, 1.2, -25, 78, 14)
view("shop_back", 13.2, 1.68, -25.5, 3, 1.5, -15, 78, 14)
view("gear", 7.5, 1.68, -26.5, 10.5, 1.2, -33.5, 74, 14)
view("workshop", -3.2, 1.68, -15, -12, 1.1, -26, 78, 14)
view("workshop_back", -13.2, 1.68, -27, -4, 1.2, -16, 78, 14)
view("bench", -7.5, 1.68, -28.4, -10, 1.15, -33.8, 74, 14)
view("lift", -5.3, 1.6, -18.2, -8.6, 0.95, -20.2, 58, 14)
view("tyres", -18.5, 1.68, -17, -23.5, 1.1, -24, 76, 14)
view("lounge", 19, 1.68, -24.5, 23.5, 0.9, -19, 78, 14)
view("night", 2.2, 1.68, -15.2, 11, 1.2, -25, 78, 22)
view("workshop_night", -3.2, 1.68, -15, -12, 1.1, -26, 78, 22)

-- Close views of single pieces.
view("close_lift", -8.6, 1.5, -16.2, -10.4, 0.7, -18, 62, 14)
view("close_bench", -8.2, 1.6, -31.9, -9, 1.35, -33.8, 76, 14)
view("close_engine", -8.6, 1.35, -25.3, -9.7, 0.75, -26.3, 56, 14)
view("close_changer", -20.7, 1.6, -22, -23.2, 0.95, -22.7, 66, 14)
view("close_dyno", -19.6, 1.6, -29.3, -21.7, 0.7, -31.6, 70, 14)
view("close_helmets", 10.6, 1.68, -32.1, 9.6, 1.6, -33.8, 62, 14)
view("close_jackets", 8.2, 1.6, -28.2, 9.3, 1.05, -29.9, 66, 14)
view("close_suit", 11.5, 1.6, -21.2, 12.5, 1.15, -22.9, 58, 14)
view("close_counter", 6, 1.6, -23.1, 6.6, 0.75, -25.2, 74, 14)
view("close_relics", 21.9, 1.68, -18.6, 23.8, 1.8, -18, 78, 14)
view("close_table", 21, 1.5, -16.4, 22.1, 0.4, -18, 62, 14)
view("wheelie", 8.6, 1.7, -14.6, 5.4, 4, -18.9, 62, 14)

view("control", -11.6, 1.6, -20.4, -10.1, 0.8, -18.3, 62, 14)
lower(1)
view("lowered", -5.3, 1.6, -18.2, -8.6, 0.75, -20.2, 62, 14)
view("close_lowered", -8.6, 1.5, -16.2, -10.4, 0.4, -18, 62, 14)
