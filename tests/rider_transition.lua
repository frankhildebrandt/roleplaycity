local Figure = require("tests.animation_figure")
local sole = require("games.linden.character.animation.soles")
local cycles = require("games.linden.vehicles.cycles")
local ride = require("games.linden.vehicles.rider")
local joints = {"pelvis", "head", "middle_01_l", "middle_01_r", "foot_l", "foot_r"}
local car = {x = 0, y = 0, z = 0, yaw = 0, crank = -1.05, steer = 0.62}

local function distance(a, b)
    return math.sqrt((a[1]-b[1])^2 + (a[2]-b[2])^2 + (a[3]-b[3])^2)
end

local function step(f, spec, last)
    f:apply(1/60)
    if f.motion.seated > 0 then ride(nil, car, f.motion, spec, 0, 0) end
    for _, joint in ipairs(joints) do
        local point = {f:at(joint)}
        assert(distance(point, last[joint]) < 0.10, "Sprung beim Haltungswechsel an " .. joint)
        last[joint] = point
    end
end

-- Follow the same actor from beside the vehicle until both hands have settled on the bar.
local function board(f, spec)
    local p, last = f.player, {}
    p.x, p.z, p.yaw = -0.9, 0.15, -0.3
    f:apply(1/60)
    for _, joint in ipairs(joints) do last[joint] = {f:at(joint)} end
    local start = last.pelvis[2]
    p.x, p.z, p.yaw, p.state.sitting, p.state.car = 0, spec.seatZ, 0, true, 1
    for i = 1, 30 do
        step(f, spec, last)
        if spec == cycles.scooter then assert(last.pelvis[2] > start-0.01, "Kurze Sitzpose auf dem Trittbrett") end
    end
    assert(f.motion.seated == 1)
    return last
end

-- A phone frees one hand and a tablet both. Returning the device restores the same grasp.
local function devices(f, spec, last)
    local leftGrip, rightGrip = last.middle_01_l, last.middle_01_r
    for _, device in ipairs({1, 2, 3, 0}) do
        f.player.state.device = device ~= 0 and device or nil
        for i = 1, 48 do step(f, spec, last) end
        local left = distance(leftGrip, last.middle_01_l)
        local right = distance(rightGrip, last.middle_01_r)
        assert(device == 2 and left > 0.05 or device ~= 2 and left < 0.001)
        assert(device ~= 0 and right > 0.05 or device == 0 and right < 0.001)
    end
end

local function trip(body, cut, spec)
    local f = Figure.new(body, {}, nil, body == 1 and 9 or 1, sole(body, cut))
    local last = board(f, spec)
    devices(f, spec, last)
    local p = f.player
    p.x, p.z, p.yaw, p.state.sitting, p.state.car = -0.9, 0.15, -0.3, nil, nil
    for i = 1, 30 do step(f, spec, last) end
    assert(f.motion.seated == 0)
end

for _, spec in ipairs({cycles.bike, cycles.scooter, cycles.moped, cycles.motorbike}) do
    for body = 1, 2 do
        trip(body, nil, spec)
        for _, cut in ipairs({1, 29, 46}) do trip(body, cut, spec) end
    end
end
print("PASS Fahrerhaltung | Aufsteigen, Telefon, Tablet und Absteigen")
