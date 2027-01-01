local Game = require("games.linden")
local Style = require("games.linden.client")
local Scene = require("engine.client.scene")
local Chassis = require("games.linden.vehicles.chassis")
local Numbers = require("games.linden.aid.litter.numbers")
local Track = require("games.linden.aid.litter.track")
local codes = require("games.linden.editor.templates").codes

-- check3d trage. The stretcher in front of a medic, with a patient, at the doors and in the car go to build/trage.
return function()
    local folder = "build/trage/"
    os.ensureDirectory("build/trage")
    local world = require("engine.world").new(Game.layout)
    Game.prepare(world)
    window.open(1280, 800, "Lindenholm · Trage", true)
    window.limit(0)
    assert(not window.visible())
    world.environment = Game.environment.preview(13)
    local style = setmetatable({}, {__index = Style})
    local scene = Scene.new(world, style, require("engine.client.fonts").new())
    local car
    for _, other in pairs(world.vehicles.list) do if other.kind == 17 and other.z < 0 then car = other end end
    local litter = world.litters:add(1, car.id)
    local medic, patient = Game.spawn(1, "Helferin"), Game.spawn(2, "Patient")
    medic.state.look, medic.state.duty, medic.state.carry = codes[3], 6, Numbers.loads + 1
    patient.state.look, patient.state.bed = codes[2], Numbers.beds + 1
    patient.state.dressed = true
    litter.taken = true
    local actors, time = {medic, patient}, 0
    local function frames(count, step)
        for _ = 1, count do
            time = time + 0.05
            if step then step(0.05) end
            patient.x, patient.z, patient.yaw = litter.x, litter.z, litter.bed.yaw or 0
            scene:update(medic, actors, time, true)
        end
    end
    local function shot(name, from, to, fov)
        local camera = {eye = {x = from[1], y = from[2], z = from[3]}, target = {x = to[1], y = to[2], z = to[3]}}
        camera.yaw = math.atan2(to[1] - from[1], from[3] - to[3])
        style.fov = fov or 45
        for i = 1, 3 do
            frames(1)
            scene:render(medic, actors, camera, time)
            if i == 3 then assert(window.screenshot(folder .. name .. ".png")) end
            window.finish()
        end
    end
    -- Along the pavement, walking.
    medic.x, medic.z, medic.yaw = -158, -113.2, -math.pi/2
    litter.stage = "push"
    medic.distance = 0
    frames(30, function(dt)
        medic.speed, medic.x, medic.distance = 1.55, medic.x + 1.55*dt, medic.distance + 1.55*dt
    end)
    local x, y, z = litter.x, litter.y, litter.z
    shot("schieben-seite", {x - 0.7, y + 1.5, z + 4.2}, {x - 0.7, y + 0.85, z})
    shot("schieben-schraeg", {x + 3.2, y + 2, z + 2.6}, {x - 0.4, y + 0.8, z})
    shot("griff", {medic.x + 0.3, y + 1.6, z + 1.7}, {medic.x + 0.35, y + 1, z}, 40)
    medic.speed = 0
    patient.state.ragdoll = true
    shot("bewusstlos", {x + 0.2, y + 2.9, z + 1.7}, {x, y + 0.8, z})
    shot("griff-nah", {medic.x + 0.9, y + 1.75, z + 0.9}, {medic.x + 0.35, y + 0.95, z}, 40)
    shot("liegen-nah", {x + 0.1, y + 1.0, z + 1.9}, {x + 0.1, y + 0.9, z}, 55)
    shot("ruhend-seite", {x, y + 1.25, z + 2.6}, {x, y + 0.9, z})
    -- Halfway out of the car.
    litter.stage, litter.time = "out", 1.3
    world.litters:follow(actors, time)
    local function at(u, h, v) local a, b = Chassis.point(car, u, v) return {a, car.y + h, b} end
    medic.yaw = car.yaw
    frames(12, function()
        litter.time = 1.35
        medic.x, medic.z = Track.grip(litter)
    end)
    litter.time = 1.3
    shot("ausladen", at(-4.2, 2.1, 8), at(0, 1.3, 4), 50)
    -- In the rail, with an attendant beside.
    litter.stage, medic.state.carry = "car", nil
    local Riders = require("games.linden.vehicles.riders")
    Riders.board(car, medic, 4)
    medic.x, medic.z = Chassis.point(car, -0.8, 1.785)
    frames(25)
    shot("im-wagen", at(-0.9, 2.65, -0.8), at(0.25, 1.6, 2.2), 80)
    assert(Track.share("out", 9) == 1 and Track.share("in", 9) == 0)
    print("PASS trage")
end
