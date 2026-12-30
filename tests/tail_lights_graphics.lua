-- Tail lamps redden the road behind a car, braking more so. The lenses show braking by day too, and ten cars fit into
-- the places for lamps.
local Scenes = require("tests.render_scenes")
local Picture = require("tests.picture")
local Chassis = require("games.linden.vehicles.chassis")
local film = require("tests.film")
local cones = 24

return function(client, game)
    Scenes.resize(960, 600)
    Scenes.start(client, game)
    client.scene:configure(film())
    local world, renderer = client.world, client.scene.renderer
    local list = world.vehicles.list
    local car = list[1]

    local function enter(hour, sky)
        Scenes.enter(client, game, {x = -108.6, z = 59.5, yaw = 0, pitch = 0.2, hour = hour, sky = sky,
                                    car = {x = -108.6, z = 53, yaw = 0}, first = true})
        Scenes.settle(client)
    end

    -- Excess of red and brightness at a place of the car, given in its own metres, with the car in this state.
    local function shot(state, u, y, v)
        car.driver, car.braking, car.signal, car.dents = state.driver, state.braking or false, state.signal or 0, state.dents or 0
        for i = 1, 5 do client:render(20 + i / 60) end
        local picture = Picture.frame(client, 20.1)
        local x, z = Chassis.point(car, u, v)
        local px, py = renderer:project(x, car.y + y, z)
        local w, h = window.size()
        local tone = Picture.tone(picture, px / w, py / h)
        return tone[1] - (tone[2] + tone[3]) / 2, tone[1] + tone[2] + tone[3]
    end

    local parked, resting, braking = {}, {driver = 2}, {driver = 2, braking = true}
    for _, sky in ipairs({"sun", "rain"}) do
        enter(22, sky)
        local dark, glow, bright = shot(parked, 0, 0, 3), shot(resting, 0, 0, 3), shot(braking, 0, 0, 3)
        print(("%s: the road behind the car is red by %.1f, %.1f and %.1f"):format(sky, dark, glow, bright))
        assert(glow > dark + 1.5, "The tail lamps leave the road dark")
        assert(bright > glow + 6, "Braking does not redden the road")
    end

    for _, hour in ipairs({12, 22}) do
        enter(hour, "sun")
        local _, tail = shot(resting, 0.671, 0.702, 2)
        local _, stop = shot(braking, 0.671, 0.702, 2)
        local _, dented = shot({driver = 2, braking = true, dents = 6 * 16}, 0.671, 0.702, 2)
        print(("%d o'clock: the lens goes from %.0f to %.0f, a dented one shows %.0f"):format(hour, tail, stop, dented))
        assert(stop > tail + 25, "Braking does not show on the lens")
        assert(dented < stop - 25, "The dented lamp still burns")
    end

    -- Ten cars in one street.
    for i = 1, 10 do
        local other = list[i]
        other.x, other.z, other.yaw = i % 2 == 0 and -105.6 or -109.4, 56 - 4 * i, 0
        other.y, other.driver, other.braking = world:height(other.x, other.z), i + 1, true
    end
    local count = 0
    local counter = setmetatable({spotLight = function() count = count + 1 end, beam = function() end}, {__index = renderer})
    world.vehicles:lights(counter)
    print(("ten cars light %d of %d cones"):format(count, cones))
    assert(count == 20 and count <= cones)
    print("PASS tail_lights")
end
