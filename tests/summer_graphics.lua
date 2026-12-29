local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Camera = require("engine.client.camera")
local templates = require("games.linden.editor.templates").codes
local arrival = require("games.linden.island.arrival")
local Lanes = require("games.linden.island.lanes")
local guests = require("tests.summer_guests")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/summer"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lindenholm · Ostküste", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0
local approaches = {trau={18,6}, kino={-17,6}, surf={20,6}, segelbar={0,32}, putt={0,21}}

-- Camera positions in the same east-facing frame as the furniture, in metres above the terrace.
local views = {
    trau = {13, {-0.17,1.66,-4.43, 0,2.4,-12, 57}, {-6,3.8,1, 0,2.1,-10, 52}, {1.2,2.2,-1, 0,1.66,-9, 61}},
    kino = {17, {0.4,1.63,-6, 0,3.92,-18, 59}, {10,6,2, 0,2.8,-11, 51}, {-1.33,2.21,-3.18, 0,3,-14, 58}},
    surf = {9, {1,1.67,-2, 0,1.7,-8, 74}, {-8,3.1,3, 0,2,-7, 53}, {8.35,1.83,-5.7, 0,1.32,-6.85, 72}},
    segelbar = {8, {-6.73,1.69,-5.39, 1.12,1.53,-8.7, 67}, {12,3,5, 0,2,-8, 48},
        {5.7,1.74,-0.48, 0,1.48,-5.41, 65}},
    putt = {13, {1.4,1.67,-6, 0,1.31,-13.7, 75}, {6.1,7.5,5, 0,1,-9, 53}, {7.21,2.16,-0.63, 1.5,1.2,-8, 61}},
}

local function inspect(site)
    local p, camera = Game.spawn(1, "Nora"), Camera.new()
    p.state.look = templates[2]
    local actors, view = {p}, views[site.id]
    local ground = world:height(site.x, site.z)
    local function point(x,y,z)
        return {x = site.x-z, y = ground+y, z = site.z+x}
    end
    local function shot(name, hour, x, y, z, u, v, w, fov)
        time = time+1
        style.fov = fov or 65
        world.environment = Game.environment.preview(hour, 60, {0.19,0,0.12,0})
        local look
        if x then
            local eye, aim = point(x,y,z), point(u,v,w)
            p.x, p.z = eye.x, eye.z
            look = {eye=eye, target=aim, yaw=math.atan2(aim.x-eye.x,eye.z-aim.z), inside=true}
        else
            p.x, p.z = arrival(world,site,p,{},Game.radius)
            p.yaw = -site.yaw
            camera.yaw, camera.pitch = site.yaw, 0.095
        end
        if name == "nah" or name == "sitz" then assert(not world:blocked(p.x,p.z,Game.radius)) end
        scene:update(p, actors, time, true)
        assert(#scene.tiles.queue == 0 and not scene.horizon.required)
        if not look then
            camera:place(world, style.viewpoint(camera, p, scene.avatars[1]))
            look = camera
        end
        local cell = world.grid:at(site.x+view[1], site.z)
        local tile = assert(scene.tiles.loaded[cell.id])
        assert(name ~= "fern" or tile.detail == 2, "Expected the coarsest tile")
        assert(name ~= "nah" or tile.detail == 0, "Expected the closest tile")
        -- Wide shadow layers update one per frame after moving the camera.
        scene:render(p, actors, look, time)
        window.finish()
        scene:render(p, actors, look, time)
        local path = output .. "/" .. site.id .. "-" .. name .. ".png"
        assert(window.screenshot(path))
        window.finish()
        print(path, tile.detail)
    end
    shot("anreise", 14)
    local x,z = unpack(approaches[site.id])
    local _,line,t = Lanes.nearest(site.x-z,site.z+x)
    local u,v = line.x+t*line.tx, line.z+t*line.tz
    assert(line.road.kind == "trail" and not world:blocked(u,v,Game.radius))
    shot("weg", 15.2, v-site.z,1.68+world:height(u,v)-ground,site.x-u, 0,1.86,-view[1]+3, 43)
    shot("nah", 15.4, unpack(view[2]))
    actors = guests(world,site,p)
    shot("sitz", 15.8, unpack(view[4]))
    shot("abend", 18.9, unpack(view[3]))
    actors = {p}
    shot("platz", 14.6, -8,14,9, 0,1,-9, 52)
    local height = site.id == "kino" and 88 or 44
    shot("fern", 15, -16,height,118, 0,2,-view[1], 10)
end

for _, site in ipairs(require("games.linden.places.summer")) do
    if not arg[4] or arg[4] == site.id then inspect(site) end
end
assert(time > 0, "Unknown summer location")
print("PASS summer graphics")
