local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Camera = require("engine.client.camera")
local Truck = require("tests.docks_truck")
local Templates = require("games.linden.editor.templates")
local Yards = require("games.linden.places.docks.yards")
local world = require("engine.world").new(Game.layout)
local style = setmetatable({}, {__index = require("games.linden.client")})
local output = arg[3] or "build/docks"
assert(os.ensureDirectory(output))
window.open(1408, 792, "Lindenholm · Nachtschicht am Südhafen", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0

-- Use the actual island, terrain streaming and camera-relative signs for every exposure.
local function save(site, name, focus, actors, camera)
    scene:render(focus, actors, camera, time)
    local path = output .. "/" .. site.id .. "-" .. name .. ".png"
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path,"rb"))
    assert(file:read(8) == "\137PNG\r\n\26\n" and file:seek("end") > 20000)
    file:close()
    local cell = world.grid:at(site.x, site.z)
    local tile = scene.tiles.loaded[cell.id]
    if name == "fern" then assert(tile and tile.detail == 2, path) end
    if name == "horizont" then assert(not tile, path) end
    if name == "spieler" then assert(tile and tile.detail <= 1, path) end
    if #actors == 2 then assert(tile and tile.detail == 0, path) end
    print(path, tile and tile.detail or "horizon")
end

local function capture(site, name, x,y,z, tx,ty,tz, fov, hour, seats, truck)
    x, z = site:point(x,z)
    tx, tz = site:point(tx,tz)
    local eye = {x = x, y = site.y+y, z = z}
    local target = {x = tx, y = site.y+ty, z = tz}
    local camera = {eye = eye, target = target, yaw = math.atan2(tx-x,z-tz)}
    local focus, actors = {id = 0, x = x, z = z}, {}
    for i, spot in ipairs(seats or {}) do
        local p = Game.spawn(i,"Gast")
        p.x, p.z = site:point(unpack(spot))
        p.state.look = Templates.codes[i+2]
        assert(not world:blocked(p.x,p.z,Game.radius))
        assert(Game.action(world,p,actors,"use") and p.state.sitting)
        actors[i] = p
    end
    time, style.fov = time+1, fov
    world.environment = Game.environment.preview(hour or 15)
    if truck then Truck.place(world,site,unpack(truck)) end
    scene:update(focus, actors, time, true)
    save(site,name,focus,actors,camera)
    if truck then assert(world.vehicles.meshes and next(world.vehicles.meshes.stock)) end
    world.vehicles = nil
end

local function play(site, target)
    local p, camera = Game.spawn(1,"Nora"), Camera.new()
    p.x, p.z, p.yaw, p.state.look = target.x, target.z, -target.yaw, Templates.codes[5]
    camera.yaw, camera.pitch = target.yaw, 0.095
    time, style.fov = time+1, 62
    world.environment = Game.environment.preview(15)
    scene:update(p,{p},time,true)
    camera:place(world,style.viewpoint(camera,p,scene.avatars[1]))
    assert(not camera.inside)
    save(site,"spieler",p,{p},camera)
end

local views = {
    zolltor = {
        {"tor", -10,3.8,24, 0,2.4,6, 58},
        {"halle", -1.6,1.66,2.22, 3.64,1.61,-6.59, 72},
        {"container", 5.38,1.63,-1.25, 5.81,1.17,-9.09, 53},
        {"papiere", -8.67,1.68,13.43, -5.34,1.54,8.48, 62},
        {"kontrolle", -3.64,1.67,-1.47, -6.03,1.11,-4.8, 63,16, {{-5.4,-4.43},{-6.52,-4.43}}},
        {"fracht", -9.93,3.8,23.64, 0,2.52,6, 51,16, {}, {0,7.56}},
        {"ausfahrt", 19.7,7.7,-23.15, 5.86,1.34,-10.54, 60,14, {}, {13.42,-7.2,true}},
    },
    altewerft = {
        {"dock", -10.86,3.62,19.82, 0,3.94,1.58, 53},
        {"rumpf", 4.66,0.22,7.23, 1.92,1.05,-4.88, 63},
        {"heck", -4.85,0.15,-15.31, 0,0.84,-11.46, 72},
        {"werkbank", -9.22,1.67,-2.16, -12.68,1.33,-6.21, 67},
        {"pause", -12.1,1.67,-3.78, -10.86,1.13,-6.81, 61,18, {{-10.78,-6.41},{-9.66,-6.41}}},
    },
    kolben = {
        {"diner", -8.72,2.79,22.64, 1.33,2.59,5.64, 52},
        {"tresen", -6.92,1.67,0.98, 1.42,1.26,-1.64, 69},
        {"fenster", 0.19,1.45,3.38, 4.87,1.17,2.55, 59},
        {"buchten", -16,5.16,21.92, -15.06,1.32,-1.34, 64},
        {"fruehstueck", 1.46,1.69,0.12, 3.06,1.19,2.95, 56,9, {{2.13,1.62},{3.99,1.62}}},
        {"rast", -23.6,3.46,18.76, -9.37,2.01,0.53, 56,16, {}, {-17.06,3.98,true}},
        {"leuchtreklame", -6.18,2.92,27.13, 1.1,3.98,7.06, 49,21},
    },
    glutkaje = {
        {"sauna", -4.34,1.83,13.43, -1.33,2.64,1.41, 54},
        {"ofen", 2.26,1.57,-3.22, -4.92,1.32,-5.51, 65},
        {"umkleide", 0.4,1.68,1.35, -4.21,1.23,-0.41, 69},
        {"bad", 10.83,1.71,4.86, 7.18,0.53,-1.21, 58},
        {"aufguss", -4.1,1.63,-3.03, -0.88,1.16,-6.61, 56,19, {{-1.75,-5.63},{-0.34,-5.63}}},
    },
    nachlauf = {
        {"rampe", -9.26,2.62,20.36, 1.06,2.63,3.34, 57},
        {"gleis", -13.1,1.89,-11.14, 3.32,1.67,-5.86, 46},
        {"einstieg", 5.12,1.68,-12.33, 4.08,1.9,-6.71, 66},
        {"treff", 1.05,2.34,-6.91, 4.24,2.06,-5.46, 67},
        {"skat", 4,2.34,-8.09, 4.1,1.98,-5.61, 68,19, {{2.14,-6.33},{5.86,-6.33}}},
    },
}

for _, target in ipairs(require("games.linden.places.docks")) do
    if not arg[4] or target.id == arg[4] then
        local site = Yards.sites[target.id]
        local function shot(name, ...)
            if not arg[5] or name == arg[5] then capture(site, name, ...) end
        end
        if not arg[5] or arg[5] == "spieler" then play(site,target) end
        shot("anreise", 0,1.68,site.distance, 0,2.06,0, 68)
        shot("nacht", 7.56,2.65,site.distance+7, 0,2.41,4, 56,21)
        shot("hof", 22,22,32, -1,0,0, 45)
        if site.id == "glutkaje" then
            shot("fern", 108,22,36, 0,2,0, 13)
            shot("horizont", 251,35,65, 0,3,0, 6)
        else
            shot("fern", -42,24,112, 0,2,0, 17)
            shot("horizont", -81,35,258, 0,3,0, 9)
        end
        for _, v in ipairs(views[target.id]) do shot(unpack(v)) end
    end
end
assert(time > 0)
