local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Riders = require("games.linden.vehicles.riders")
local codes = require("games.linden.editor.templates").codes

-- check3d rettungswagen. The ambulance from all sides, its sick bay and the blue lights go to build/rettungswagen.
return function()
    local folder = "build/rettungswagen/"
    os.ensureDirectory("build/rettungswagen")
    local world = require("engine.world").new(Game.layout)
    local fleet = require("games.linden.vehicles").new(world)
    world.vehicles = fleet
    window.open(1280, 800, "Lindenholm · Rettungswagen", true)
    window.limit(0)
    assert(not window.visible())
    local style = setmetatable({}, {__index = Style})
    local scene = Scene.new(world, style, require("engine.client.fonts").new())
    local time, car = 0, fleet:add(120, 17, {x = 247, z = 16}, math.rad(-120))
    local actors = {}
    local function board(seat, duty)
        local p = Game.spawn(seat, "Gast " .. seat)
        p.state.look, p.state.duty = codes[seat + 2], duty
        Riders.board(car, p, seat)
        local place = require("games.linden.vehicles.seating").place(car, seat)
        p.x, p.z = Chassis.point(car, place.x, place.z)
        p.yaw = car.yaw
        actors[seat] = p
    end
    local function shot(name, from, to, fov)
        local x, z = Chassis.point(car, from[1], from[3])
        local u, v = Chassis.point(car, to[1], to[3])
        local camera = {eye = {x = x, y = car.y + from[2], z = z}, target = {x = u, y = car.y + to[2], z = v},
                        yaw = math.atan2(u - x, z - v)}
        style.fov = fov
        local me = actors[1] or Game.spawn(9, "Zuschauer")
        if not actors[1] then me.x, me.z = x, z end
        for i = 1, 4 do
            time = time + 0.4
            scene:update(me, actors, time, true)
            scene:render(me, actors, camera, time)
            if i == 4 then assert(window.screenshot(folder .. name .. ".png")) end
            window.finish()
        end
    end
    world.environment = Game.environment.preview(13)
    shot("vorn", {-4.6, 1.9, -6.4}, {0, 1.35, 0}, 42)
    shot("rechts", {7.6, 1.9, -1.4}, {0, 1.45, 0}, 52)
    shot("hinten", {-4.4, 2.1, 7.4}, {0, 1.5, 0.6}, 42)
    car.gate, car.litterAway = 1, true
    shot("offen", {1.4, 2.0, 7.9}, {0.1, 1.8, 0}, 42)
    car.litterAway = false
    shot("trage", {-0.3, 2.35, 5.2}, {0.15, 1.7, 0}, 55)
    car.gate = 0
    board(1, 6) board(3, 7) board(4, 8)
    shot("innen", {0.7, 2.55, -0.9}, {-0.3, 1.9, 2.4}, 85)
    shot("innen-hinten", {0.1, 2.6, 3.2}, {0.1, 1.9, -0.5}, 85)
    -- Both stand in their bays, with room behind them for the stretcher.
    local own = car
    actors[1], actors[3], actors[4] = nil
    for _, parked in pairs(fleet.list) do
        if parked.base == 2 and parked ~= own then
            car = parked
            shot("platz-" .. car.id, {-5, 5, 10}, {0, 1.2, 1}, 60)
            shot("platz-" .. car.id .. "-vorn", {3, 3, -10}, {0, 1.2, 1}, 60)
        end
    end
    car = own
    world.environment = Game.environment.preview(22)
    car.horn = 1
    shot("nacht", {-4.6, 1.9, -6.4}, {0, 1.35, 0}, 42)
    print("PASS rettungswagen")
end
