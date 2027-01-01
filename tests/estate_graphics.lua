-- Views of the villa at 15 Net Loft Road: check3d estate [output] [names]
local Game = require("games.linden")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local style = setmetatable({}, {__index = require("games.linden.client")})
local output = arg[3] or "build/estate"
assert(os.ensureDirectory(output))
window.open(1536, 864, "Estate", true)
window.limit(0)
local scene = Scene.new(world, style, require("engine.client.fonts").new())
scene:configure(require("tests.film")())
local time = 0

-- The storey is that of the person who looks. Without one the camera flies.
local function view(name, x, y, z, tx, ty, tz, fov, hour, floor)
    if arg[4] and not ("," .. arg[4] .. ","):find("," .. name .. ",", 1, true) then return end
    local camera = {eye = {x = x, y = y, z = z}, target = {x = tx, y = ty, z = tz}, yaw = math.atan2(tx - x, z - tz), overview = not floor}
    local focus = {id = 0, x = x, z = z, state = {floor = floor}}
    time, style.fov = time + 1, fov
    world.environment = Game.environment.preview(hour, nil, {0.64, 0, 0.07, 0.56})
    -- The rooms of a house load over several frames.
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

view("front", 1160, 5, 12768, 1151, 4, 12800, 62, 10)
view("air", 1186, 26, 12842, 1152, 0, 12814, 62, 15)
view("rear", 1143, 4.5, 12837, 1153, 2, 12812, 66, 15)
view("roof", 1139, 8.6, 12808, 1152, 7.2, 12800, 70, 16, 2)
view("living", 1146.5, 1.75, 12801.6, 1155, 1.1, 12808, 74, 15, 0)
view("flag", 1156.6, 1.75, 12814.6, 1163.8, 1.5, 12821, 80, 15, 0)
view("entrance", 1156.2, 1.75, 12826.4, 1161, 1.4, 12821.5, 74, 15, 0)
view("lounge", 1161.4, 1.75, 12825.4, 1170, 1.2, 12821, 80, 15, 0)
view("lounge_back", 1167.5, 1.75, 12825.5, 1160.5, 1.3, 12820, 80, 15, 0)
view("lounge_night", 1161.4, 1.75, 12825.4, 1170, 1.2, 12821, 80, 22, 0)
view("pool", 1154, 1.75, 12826.5, 1143, 0.6, 12818, 74, 11, 0)
view("garden_night", 1143, 4.5, 12837, 1153, 2, 12812, 66, 21.5)
view("pool_edge", 1138.2, 1.75, 12822.5, 1146, 0, 12819, 74, 15, 0)
view("fire", 1143.6, 1.75, 12829.5, 1141.5, 0.4, 12831.4, 64, 20.5, 0)
view("basket", 1158.2, 1.75, 12821.6, 1161, 1.7, 12819.4, 50, 14, 0)
view("lawn", 1152, 3, 12824, 1162, 0, 12833, 74, 15, 0)

-- A view from inside the house. Places are given on the floor plan: x to the west, z to the street.
local Site = require("games.linden.klint.breakers.estate.site")
local eye = {[0] = 2.0, 5.3, 8.6}
local function indoors(name, floor, x, z, tx, tz, hour, drop)
    view(name, Site.x - x, eye[floor], Site.z - z, Site.x - tx, eye[floor] - (drop or 0.45), Site.z - tz, 82, hour or 14, floor)
end

indoors("in_hall", 0, -3.3, 7.2, -3.4, 0)
indoors("in_living", 0, 3.9, 0.8, -5, -5)
indoors("in_lookout", 0, -3, 0.8, 4, -5)
indoors("in_kitchen", 0, 4.6, -6.9, 10.5, 1)
indoors("in_spa", 0, -6.6, -7.2, -10.6, 1)
indoors("in_cinema", 0, 3.4, 1.5, 3.4, 7)
indoors("in_guest", 0, 8.5, 1.7, 9.6, 7)
indoors("in_master", 1, -2.5, 0.9, -3.2, -4)
indoors("in_gallery", 1, -1.1, -0.1, 3, -4)
indoors("in_bed", 1, 3.3, -0.5, 7, -4)
indoors("in_bed_west", 1, 9.2, -0.6, 8.2, -4)
indoors("in_study", 1, 5, 1.5, 5.8, 5)
indoors("in_deck", 1, 11.2, -5.2, 0, -6.8)
indoors("in_bar", 2, 4.3, -1.3, 2, 4)
indoors("in_roof_rear", 2, 10.8, -2.2, -2, -3.6)
indoors("in_roof_left", 2, -1.9, -1.4, -5.5, 4.5)
indoors("in_roof_right", 2, 6.8, -1.2, 9.4, 5)

-- The street side from both sides of the distance where the painted rooms give way to the real ones.
for _,gap in ipairs({100,80,70,60}) do
    view("gap_"..gap, Site.x+2, 1.75, Site.z+Site.d/2+gap, Site.x-2, 2.6, Site.z, 40, 11, 0)
    view("night_"..gap, Site.x+2, 1.75, Site.z+Site.d/2+gap, Site.x-2, 2.6, Site.z, 40, 22, 0)
end
