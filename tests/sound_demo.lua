-- Render a short island walk with only the native game's stereo mixer, no microphones or window.
return function(file)
    local sound, client, figure, step = require("tests.sound_scene")(audio.effects())
    local world, me = client.world, figure.player
    local cafe = world.grid:at(0,0).shops[2].door
    local weather = world.environment.weather
    local car = world.vehicles.list[1]
    local output = assert(io.open(file, "wb"))
    local function run(seconds, speed, update)
        me.speed = speed
        for i = 1, seconds*60 do
            if update then update(i/60) end
            step(1/60)
            assert(output:write(sound.bank.mixer:render(800)))
        end
    end
    me.x, me.z = -3825, -1230
    run(1, 0)
    run(3, 1.55)
    run(2, 3.8, function(t) client.camera.yaw = t*0.9 end)
    me.x, me.z, client.camera.yaw = cafe.x, cafe.z+3.4, 0
    run(1, 1.55)
    world.open[cafe.id] = true
    run(3, 1.55)
    world.open[cafe.id] = nil
    run(1.5, 0)
    client.editor.active, client.editor.inventory = true, {}
    run(1, 0)
    client.session.inbox.economy = {status="bought"}
    run(1, 0)
    client.editor.active, client.editor.inventory = false, nil
    run(1.5, 0)
    me.x, me.z, me.yaw = cafe.x, cafe.z+2.2, math.pi
    world.open[cafe.id] = true
    run(2, 1.55, function(t) weather[2], weather[4] = 0.41*t, 0.86 end)
    world.open[cafe.id] = nil
    car.x, car.z = me.x-9, me.z-3
    run(1, 1.55)
    car.driver = 2
    run(2.5, 0)
    run(3, 0, function(t)
        car.speed = math.min(13, 5*t)
        car.x = car.x + car.speed/60
        weather[2] = 0.82-t/6
    end)
    run(2, 0, function(t)
        car.speed = math.max(0, 13-9*t)
        car.x = car.x + car.speed/60
    end)
    car.driver = nil
    run(1.5, 0)
    output:close()
    sound:close()
end
