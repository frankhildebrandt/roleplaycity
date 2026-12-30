local Scenes = require("tests.render_scenes")
local Tuning = require("games.linden.vehicles.tuning")
local Riders = require("games.linden.vehicles.riders")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local pilot = require("tests.road_pilot")
local dt = 1 / 60

-- check3d chase. Drive a tuned car like a player would and take pictures through the game's own camera: at speed, in a
-- drift, with a burnout, with nitrous oxide at night and rolling over. They land in build/chase-*.png.
return function(client, game)
    Scenes.resize(1600, 1000)
    client.scene:configure(require("tests.film")())
    local fleet, time = client.world.vehicles, 0
    local start, drive = pilot("Talstraße", 62)
    local car = fleet:add(1, 16, start, start.yaw)
    local fit = Tuning.decode(car.spec, Tuning.stock)
    for key, value in pairs({nitro = 2, charger = 2, exhaust = 2, spoiler = 4, glow = 8, pulse = 1}) do fit[key] = value end
    Tuning.apply(car, Tuning.encode(fit))
    local me = Scenes.start(client, game)
    Riders.board(car, me, 1)

    local clear
    local function begin(hour)
        car.x, car.z, car.yaw, car.y = start.x, start.z, start.yaw, client.world:height(start.x, start.z)
        car.vx, car.vz, car.turn, car.speed, car.gear, car.steer = nil, nil, nil, 0, 0, 0
        me.standing, me.yaw, client.camera.car = {x = car.x, z = car.z}, car.yaw, nil
        clear = {sky = "sun", hour = hour, x = car.x, z = car.z}
        client.world.environment = Scenes.climate(game, clear)
        client.actors:update(client.session.players, 1)
        Scenes.settle(client)
    end
    local function run(seconds, name, move)
        for i = 1, seconds * 60 do
            time = time + dt
            fleet:step(me, move or drive(car), dt)
            client.world.environment = Scenes.climate(game, clear, clear.hour + time * 12 / 3600)
            client.world.environment.seconds = time
            client.actors:update(client.session.players, dt)
            client:render(time, i == seconds * 60 and name and "build/chase-" .. name .. ".png" or nil)
        end
    end

    begin(15)
    run(1, "start")
    run(6, "tempo")
    run(0.8, "drift", {right = 1, run = true, forward = 0})
    run(0.7, "rauch", {right = 1, forward = 1})
    begin(22)
    run(5)
    run(1, "nos", {forward = 1, control = true})
    begin(15)
    run(5)
    Tumble.start(car, 0.12, 0.25, 4.2, 0.4, -2.6)
    run(0.45, "sprung")
    run(0.5, "ueberschlag")
    run(5, "dach")
    assert(car.damage > 0 and car.dents > 0)
    print("PASS chase graphics")
end
