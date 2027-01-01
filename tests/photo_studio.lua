local Optics = require("games.linden.photos.optics")
local Scenes = require("tests.render_scenes")
local Studio = {}

-- Drive the finder of a hidden client through a fixed scene without input, network or wall clock.
function Studio.new(client, game)
    local self = setmetatable({client = client, game = game, time = 0}, {__index = Studio})
    self.directory = assert(os.getenv("RPC_PHOTO_DIRECTORY"), "Specify a temporary photo directory")
    assert(os.ensureDirectory(self.directory))
    self.me = Scenes.start(client, game)
    window.limit(0)
    return self
end

function Studio:enter(scene, width, height)
    window.resize(width or 1280, height or 800)
    Scenes.enter(self.client, self.game, scene)
    Scenes.settle(self.client)
    self.client.photos:act(self.client, "finder")
    self:draw(2)
end

-- Draw some frames and keep the last one as a picture of the finder when it has a name.
function Studio:draw(count, name)
    for i = 1, count or 1 do
        self.time = self.time + 1 / 60
        self.client:render(self.time, name and i == count and self.directory .. "/" .. name .. ".png" or nil)
    end
end

-- Move the free camera to a place as seen from the figure: metres ahead, to the right and up, aimed at a height.
function Studio:aim(ahead, right, up, height)
    local camera, me = self.client.photos.camera, self.me
    local s, c = math.sin(me.yaw), math.cos(me.yaw)
    local ground = self.client.world:height(me.x, me.z)
    local x, z = me.x + s * ahead + c * right, me.z + c * ahead - s * right
    camera.eye = {x = x, y = ground + up, z = z}
    camera.yaw = math.atan2(me.x - x, z - me.z)
    camera.pitch = math.atan2(up - height, math.sqrt((x - me.x)^2 + (z - me.z)^2))
    camera:aim()
    self:draw(8)
end

-- Cars that follow the street with their lights on. Each has a place, a heading and a speed.
function Studio:traffic(cars)
    self.cars = cars
    for i, row in ipairs(cars) do
        local car = self.client.world.vehicles.list[i + 1]
        car.yaw, car.driver, car.speed, row.car = row.yaw, 2, row.speed, car
        car.ignition = true
        car.x, car.z = row.x, row.z
    end
    self:advance(0)
end

function Studio:advance(seconds)
    local climate = self.client.world.environment
    climate.seconds = climate.seconds + seconds
    for _, row in ipairs(self.cars or {}) do
        local car = row.car
        car.x, car.z = car.x + math.sin(car.yaw) * row.speed * seconds, car.z + math.cos(car.yaw) * row.speed * seconds
        car.y = self.client.world:height(car.x, car.z)
    end
    self.client.actors:update(self.client.session.players, seconds)
end

function Studio:focal(millimetres)
    self.client.photos.camera.fov = Optics.fov(millimetres, (Optics.crop(window.size())))
end

-- Release the shutter, wait for the file and give it a readable name. Returns the seconds of the exposure alone.
function Studio:shoot(name)
    local photo, client = self.client.photos, self.client
    photo:act(client, "shutter")
    local shot, start = assert(photo.shot), clock.now()
    while photo.shot do
        if shot.ready and shot.step then self:advance(shot:step()) end
        self:draw()
    end
    local seconds = clock.now() - start
    assert(shot.ok, photo.toast)
    while photo.pending do
        clock.sleep(2)
        photo:update(client)
        assert(clock.now() - start < 120)
    end
    local last = assert(photo.last, photo.toast)
    local path = self.directory .. "/" .. name .. ".png"
    os.remove(path)
    assert(os.rename(last.path, path))
    print(("PHOTO %s %dx%d, %d passes in %.2f s"):format(name, last.w, last.h, shot.count or 1, seconds))
    photo:act(client, "redo")
    self:draw(2)
    return seconds, path
end

return Studio
