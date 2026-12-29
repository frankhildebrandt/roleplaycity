-- Feed regular movement and use actions to the native demo, keeping the camera on the avatar.
local Game = require("games.linden")
local Motion = require("games.linden.doors.motion")
local Pace = require("tests.pace")

return function(world, player, camera, dispatch, frame, directory)
    local time = 0
    local function stepTo(x, z, floor)
        for _ = 1, Pace.ticks(x-player.x, z-player.z) do
            local dx, dz = x - player.x, z - player.z
            local distance = math.sqrt(dx*dx+dz*dz)
            if distance < .00001 then break end
            local dt = math.min(1/30, distance/Pace.walk)
            Game.step(world, player, {x = dx/distance, z = dz/distance}, dt)
            player.distance = player.distance + dt*player.speed
            time = time + dt
        end
        assert(math.abs(player.x-x)+math.abs(player.z-z) < .001 and player.state.floor == floor)
    end
    local function capture(name, yaw, pitch)
        camera.yaw, camera.pitch = yaw, pitch
        time = time + .1
        frame(time, 1/60, directory .. "/" .. name .. ".png")
    end

    capture("steuerung", .08, -.085)
    stepTo(-1.6, 6.61, 0)
    stepTo(-6.1875, 6.61, 0)
    stepTo(-6.1875, 1.935, 3)
    capture("aufstieg", 0, -.19)
    assert(math.abs(camera.floor-1.92) < .001)
    stepTo(-6.1875, -2.775, 1)
    stepTo(-11.895, -2.775, 1)
    stepTo(-11.895, 10.265, 1)
    stepTo(-12.366, 10.265, 1)
    local verb, door = Game.interaction(world, player, {player})
    assert(verb == "open" and door.number == 11)
    dispatch("camera")
    capture("zimmer11", -1.165, .132)
    assert(camera.inside and math.abs(camera.floor-3.84) < .001)
    dispatch("use")
    time = time + Motion.opening + .01
    frame(time, 1/60)
    assert(world.open[door.id] and door.object.yaw == door.yaw+math.pi/2)
    stepTo(-15.29, 10.265, 1)
    dispatch("use")
    assert(not world.open[door.id])
    stepTo(-15.625, 10.265, 1)
    stepTo(-15.625, 8.735, 1)
    stepTo(-15.344, 7.818, 1)
    dispatch("use")
    assert(player.state.sitting)
    frame(time+.2, 1/60)
    assert(door.object.yaw == door.yaw)
    dispatch("use")
    assert(not player.state.sitting and math.abs(player.z-7.818) < .001)
    print("PASS native walk, stairs, camera, room 11, hinged door, armchair and HUD")
end
