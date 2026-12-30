local Driving = require("games.linden.settings.driving")
local Riders = require("games.linden.vehicles.riders")
local Scenes = require("tests.render_scenes")
local film = require("tests.film")
local pilot = require("tests.road_pilot")
local dt = 1 / 60

local function median(values)
    table.sort(values)
    return values[math.ceil(#values / 2)], values[math.ceil(#values * 0.1)]
end

-- check3d driving_cost [profile]. Compare the three choices for the picture at the wheel in one drive. They take turns
-- every few frames, so other work on the machine hits all of them alike. The switch itself is measured as well.
return function(client, game)
    local values = require("games.linden.settings.options").read()
    require("games.linden.settings.presets").apply(values, tonumber(arg[3] or 2))
    Scenes.resize(1920, 1200)
    client.scene:configure(film(values))
    local start, drive = pilot("Talstraße", 50)
    local fleet = client.world.vehicles
    local car = fleet:add(1, 16, start, start.yaw)
    local me = Scenes.start(client, game)
    Riders.board(car, me, 1)
    me.standing = {x = car.x, z = car.z}
    client.world.environment = Scenes.climate(game, {sky = "sun", hour = 12})
    client.actors:update(client.session.players, 1)
    Scenes.settle(client)
    local frames, switches = {{}, {}, {}}, {{}, {}, {}}
    for round = 1, 24 do
        local level = (round - 1) % 3 + 1
        local begin = clock.now()
        client.scene:configure(Driving.ease(film(values), level))
        for i = 1, 30 do
            fleet:step(me, drive(car), dt)
            client.actors:update(client.session.players, dt)
            client:render((round * 30 + i) * dt)
            assert(window.syncGPU())
            local now = clock.now()
            table.insert(i == 1 and switches[level] or i > 6 and frames[level] or {}, (now - begin) * 1000)
            begin = now
        end
    end
    for level, name in ipairs(Driving.names) do
        local middle, best = median(frames[level])
        print(("%-12s median %.1f ms, best tenth %.1f ms, switch %.1f ms"):format(name, middle, best, (median(switches[level]))))
    end
end
