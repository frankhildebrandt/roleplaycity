-- Send two superimposed doorways through the actual server and snapshot code.
local Motion = require("games.linden.doors.motion")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")

return function()
    local sim = Simulation.new(Game)
    local objects = sim.world.objects
    local byNumber = {}
    for _, box in ipairs(objects.motelDoors) do byNumber[box.number] = box end
    local ground, upper = byNumber[1], byNumber[11]
    assert(ground.x == upper.x and ground.z == upper.z and ground.id ~= upper.id)

    local function join(id, name, door, distance)
        local player = sim:join(id, name)
        player.x, player.z = door.x + distance*door.sin, door.z + distance*door.cos
        player.state.floor = door.floor
        sim.interest:update(player)
        return player
    end
    local a = join(1, "Nora", ground, .87)
    local b = join(2, "Emil", upper, -1.79)

    local function sync(lowerOpen, upperOpen)
        for _, viewer in ipairs({a, b}) do
            local snap = assert(Protocol.readSnapshot(Protocol.snapshot(sim, viewer), Game))
            assert(snap.players[a.id].state.floor == 0 and snap.players[b.id].state.floor == 1)
            Motion.display({objects = objects, open = snap.open})
            for _, door in ipairs(objects.motelDoors) do
                local open = (door == ground and lowerOpen) or (door == upper and upperOpen)
                assert((snap.open[door.id] or false) == open)
                assert(door.object.yaw == door.yaw + (open and math.pi/2 or 0))
            end
        end
    end

    sync(false, false)
    assert(sim:action(a, "use"))
    sync(true, false)
    assert(sim:action(b, "use"))
    sync(true, true)
    local visitor = join(3, "Jan", ground, 0)
    for _ = 1, 8 do sim:step() end
    assert(not sim:action(a, "use"), "Door closed on a visitor")
    assert(sim:action(b, "use"), "Guest on the other floor blocked the door")
    sync(true, false)
    sim:leave(visitor.id)
    assert(sim:action(a, "use"))
    sync(false, false)
    print("PASS motel door replication, floor separation and occupied thresholds")
end
