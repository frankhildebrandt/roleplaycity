local Settings = require("games.linden.photos.settings")
local Studio = require("tests.photo_studio")
local day = {x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 15, sky = "sun"}
local night = {x = -108, z = 60, yaw = 0, pitch = 0.05, hour = 22, sky = "sun"}
local Shots = {}

-- Stand in front of the face, see Studio:aim().
local function portrait(studio, scene)
    studio:enter(scene)
    studio:aim(-2.3, 0.35, 1.62, 1.55)
end

local function choose(photo, values)
    photo.settings = Settings.new()
    for key, value in pairs(values) do photo.settings[key] = value end
end

local function pair(studio, photo, name, focal, values)
    photo.size, photo.factor = 2, 4
    choose(photo, values)
    studio:draw(2)
    studio:focal(focal)
    studio:draw(24, name .. "-sucher")
    return studio:shoot(name)
end

function Shots.standard(studio, photo)
    studio:enter(day)
    studio:aim(3, 0.6, 1.6, 1.3)
    photo.size, photo.factor = 2, 4
    studio:draw(30, "standard-sucher")
    studio:shoot("standard-foto")
end

function Shots.portraet(studio, photo)
    portrait(studio, day)
    pair(studio, photo, "portraet-85mm-f1.4", 85, {stop = 1.4})
    pair(studio, photo, "portraet-85mm-f11", 85, {stop = 11})
end

function Shots.nachtportraet(studio, photo)
    portrait(studio, night)
    pair(studio, photo, "nachtportraet-85mm-f1.4", 85, {stop = 1.4})
end

function Shots.weitwinkel(studio, photo)
    studio:enter(day)
    studio:aim(-2, 1.2, 0.5, 1.2)
    pair(studio, photo, "weitwinkel-20mm-f8", 20, {stop = 8})
end

function Shots.iso(studio, photo)
    portrait(studio, night)
    pair(studio, photo, "iso-100", 50, {stop = 2.8, iso = 100})
    pair(studio, photo, "iso-12800", 50, {stop = 2.8, iso = 12800})
end

-- Four seconds on a street at night. The same view at a sixtieth of a second shows where the cars are.
function Shots.langzeit(studio, photo)
    studio:enter(night)
    studio:aim(6, 4.2, 1.9, 1.2)
    photo.hide = true
    local cars = {{x = -109.7, z = 30, yaw = 0, speed = 9}, {x = -106.3, z = -20, yaw = math.pi, speed = 11},
                  {x = -109.7, z = 4, yaw = 0, speed = 9}}
    for name, values in pairs({["nacht-60stel"] = {seconds = 1 / 60, stop = 2.8}, ["nacht-4s"] = {seconds = 4, stop = 8}}) do
        studio:traffic(cars)
        pair(studio, photo, name, 28, values)
    end
end

function Shots.wasser(studio, photo)
    studio:enter({x = -9.1, z = -70.5, yaw = math.pi, pitch = 0.05, hour = 15, sky = "sun"})
    studio:aim(0.4, 0, 1.5, 1.5)
    studio.client.photos.camera.yaw = studio.client.photos.camera.yaw + math.pi
    photo.hide = true
    pair(studio, photo, "wasser-250stel", 35, {seconds = 1 / 250})
    pair(studio, photo, "wasser-4s", 35, {seconds = 4, stop = 11})
end

-- The finder in a large and a small window, with a click on the background and the coloured edges of the sharp zone.
function Shots.sucher(studio, photo)
    portrait(studio, day)
    choose(photo, {stop = 2, grid = true, vignette = 0.5})
    studio:draw(1)
    studio:focal(50)
    studio:draw(20, "sucher-gross")
    photo.aim = {x = 0.12, y = 0.5}
    studio:draw(20, "sucher-klick")
    assert(photo.print.focus > 5, "The click has to find the background")
    photo.settings.focus, photo.settings.peaking = nil, true
    studio:draw(20, "sucher-kanten")
    window.resize(560, 420)
    studio:draw(20, "sucher-klein")
    photo.settings = Settings.new()
    studio:draw(20, "sucher-klein-standard")
end

-- The sharp plane belongs to a click on the figure, and 8K shows no seams between its rasters.
function Shots.gross(studio, photo)
    portrait(studio, day)
    photo.size, photo.factor = 3, 2
    choose(photo, {stop = 2, iso = 400})
    studio:focal(50)
    photo.aim = {x = 0.5, y = 0.45}
    studio:draw(20, "gross-8k-sucher")
    assert(math.abs(photo.print.focus - 2.2) < 0.4, "The click has to find the chest")
    studio:shoot("gross-8k")
end

-- Escape gives the camera back in the middle of a long exposure.
function Shots.abbruch(studio, photo)
    local client = studio.client
    studio:enter(night)
    choose(photo, {seconds = 8})
    studio:draw(2)
    local camera, eye, graphics = photo.camera, photo.camera.eye, client.scene.graphics
    photo:act(client, "shutter")
    repeat
        if photo.shot.ready and photo.shot.step then studio:advance(photo.shot:step()) end
        studio:draw()
    until photo.shot.done > 20
    assert(pictures.busy() and client.scene.still and client.scene.graphics ~= graphics)
    photo:close(client)
    studio:draw(2)
    assert(not pictures.busy() and not client.scene.still and not client.session.tape and not client.scene.photoCamera)
    assert(camera.eye.x == eye.x and camera.eye.y == eye.y and camera.eye.z == eye.z)
    assert(not camera.optics and not camera.sampleX)
    print("PASS cancelled exposure")
end

-- check3d objektiv [name]. Every name stands on its own, so several processes can share the work.
return function(client, game)
    local studio = Studio.new(client, game)
    for name, take in pairs(Shots) do
        if not arg[3] or name == arg[3] then take(studio, client.photos) end
    end
end
