local Chassis = require("games.linden.vehicles.chassis")
local Signal = require("tests.signal")
local encoded = opus.Encoder.new():encode(Signal.frame(17))

local function board(r, car, c, seat)
    local door = car.spec.seats[seat].door
    r:at(c, Chassis.point(car, door.side*(car.spec.halfWidth+.445), door.z))
    c:action("use")
    r:wait("board", function() return c.players[c.id].state.seat == seat end)
end

local function speak(r, driver, rider, walker, direct)
    local cabin, outside
    rider.listen = function(id, gain, bytes)
        assert(bytes == encoded and id == (direct and 0 or driver.id))
        cabin = gain
    end
    walker.listen = function(id, gain, bytes)
        assert(not direct and id == driver.id and bytes == encoded)
        outside = gain
    end
    driver:voice(encoded)
    r:wait("voice packet", function() return cabin and (direct or outside) end)
    assert(cabin > .95)
    return outside
end

return function(r, driver, rider, walker)
    local car = r.sim.world.vehicles.list[1]
    board(r, car, driver, 1)
    board(r, car, rider, 2)
    r:at(walker, Chassis.point(car, -car.spec.halfWidth-.56, car.spec.seatZ))
    r:wait("car snapshot", function()
        local a = walker.players[driver.id]
        local b = rider.players[driver.id]
        return a and b and a.state.car == car.id and b.state.seat == 1
            and r.sim.tick >= r.sim.players[driver.id].nextAction
    end)
    local closed = speak(r, driver, rider, walker)
    driver:action("window")
    r:wait("window", function() return car.windows == 1 and not car.panes end)
    local open = speak(r, driver, rider, walker)
    assert(closed < .14 and open > 5*closed)
    driver:action("app call " .. rider.inbox.number)
    r:wait("ring", function() return rider.inbox.call end)
    local line = rider.inbox.call.key
    rider:action("app pick " .. line)
    r:wait("call", function() return driver:line() and rider:line() end)
    assert(not speak(r, driver, rider, walker, true))
    driver:action("app hang " .. line)
    r:wait("hang up", function() return not driver:line() and not rider:line() end)
    rider.listen, walker.listen = nil, nil

    driver:move(0, -1, false)
    r:wait("motion", function() return car.speed > .5 end)
    driver:move(0, 0, false)
    r:wait("parking", function() return car.speed == 0 and r.sim.tick >= r.sim.players[driver.id].nextAction end)
    driver:action("use")
    rider:action("use")
    r:wait("exit", function()
        return not driver.players[driver.id].state.car and not rider.players[rider.id].state.car
    end)
    print(("PASS shared ride | closed %.2f, open %.2f, private call isolated"):format(closed, open))
end
