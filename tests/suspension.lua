package.path = "./?.lua;./?/init.lua;" .. package.path

local Suspension = require("games.linden.vehicles.suspension")
local Chassis = require("games.linden.vehicles.chassis")
local models = require("games.linden.vehicles.catalog")
local abs, max = math.abs, math.max
local flat = {height = function() return 7 end}
local masses = {1190, 1120, 1860, 1710, 2290, 2240, 1850, 6480, 8920, 1260, 1480, 90, 97, 178, 272, 1420, 5150, 1610, 1365, 1290}

local function vehicle(kind)
    return {x = 0, y = 7, z = 0, yaw = 0, kind = kind, spec = models[kind], speed = 8, steer = 0, wheel = 0}
end

local function close(a, b, tolerance)
    assert(abs(a-b) < tolerance, ("%.9f differs from %.9f"):format(a,b))
end

-- Check the whole force balance, including the unsprung wheel masses.
local function hold(car, mass, acceleration, sideways)
    for i = 1, 180 do Suspension.step(flat, car, 1/60, mass, acceleration, sideways) end
    local s, total = car.suspension, 0
    for _, wheel in ipairs(s.wheels) do
        assert(wheel.contact and wheel.load > 0)
        total = total + wheel.load
    end
    close(total, mass*9.81, mass*0.001)
    return s
end

local function transfer(kind, mass)
    local car = vehicle(kind)
    local s = Suspension.step(flat, car, 0, mass)
    local wheels = s.wheels
    assert(#wheels == (car.spec.cycle and 2 or 4) and s.y == 7 and s.pitch == 0 and s.roll == 0)
    for _, wheel in ipairs(wheels) do close(wheel.load, mass*9.81/#wheels, 1e-6) end
    hold(car, mass, car.spec.acceleration or 5, 0)
    assert(s.pitch > 0 and wheels[1].load < wheels[2].load and wheels[1].travel < 0)
    hold(car, mass, -car.spec.brake, 0)
    assert(s.pitch < 0 and wheels[1].load > wheels[2].load and wheels[1].travel > 0)
    hold(car, mass, 0, 4)
    if car.spec.cycle then assert(s.roll < 0)
    else assert(s.roll > 0 and wheels[1].load > wheels[3].load) end
    local roll = s.roll
    hold(car, mass, 0, -4)
    close(s.roll, -roll, 1e-5)
    hold(car, mass, 0, 0)
    assert(car.suspension == s and car.y == 7 and car.speed == 8 and car.yaw == 0)
    close(abs(s.pitch)+abs(s.roll)+abs(s.vertical)+abs(s.y-7), 0, 1e-5)
end

local function checkWheels(s)
    for _, wheel in ipairs(s.wheels) do
        assert(wheel.travel <= s.strut.bump+1e-8 and wheel.travel >= -s.strut.droop-1e-8)
        assert(wheel.y >= wheel.ground-1e-8 and wheel.load >= 0)
        if not wheel.contact then assert(wheel.load == 0) end
    end
end

-- Hit a single kerb and then lose support over a hole. Even a long frame or
-- a collision impulse must keep the wheel inside its travel limits.
local function kerb(kind, mass)
    local car, height = vehicle(kind), 0
    local world = {height = function(_, x, z) return 7 + (x <= 0 and z < 0 and height or 0) end}
    local s = Suspension.step(world, car, 0, mass)
    height = 0.115
    Suspension.step(world, car, 1/60, mass)
    local first = s.wheels[1]
    assert(s.y > car.y and s.pitch > 0 and first.travel > 0 and first.contact)
    if not car.spec.cycle then assert(s.roll < 0 and s.wheels[3].travel < 0) end
    height = -0.25
    Suspension.step(world, car, 1/60, mass)
    assert(not first.contact and first.load == 0 and first.y > first.ground)
    for i = 1, 90 do
        height = 0.115*math.sin(i*0.19)
        Suspension.step(world, car, i%25 == 0 and 1 or 1/72, mass, -200, 300)
        assert(abs(s.y-7) < 0.4 and abs(s.pitch) < 0.5 and abs(s.roll) < 0.55)
        checkWheels(s)
    end
    hold(car, mass, 0, 0)
    close(Chassis.bodyY(car), 7, 1e-5)
    assert(first.contact and first.load > 0)
    height = 2.5
    Suspension.step(world, car, 1/60, mass)
    assert(abs(s.pitch) < 0.5 and abs(s.roll) < 0.5)
    checkWheels(s)
end

-- Compare the same two seconds of undulating ground and load reversals at
-- common timestamps. Use metres at the axles, independent of wheelbase.
local function trace(kind, hz)
    local car, samples = vehicle(kind), {}
    local road = {height = function(_, x, z) return 7+0.022*math.cos(z*0.75)+x*0.013*math.sin(z) end}
    Suspension.step(road, car, 0, masses[kind])
    for i = 1, 2*hz do
        car.z = -7*i/hz
        local a = i <= hz/2 and 3 or i <= hz and -4 or 0
        local s = Suspension.step(road, car, 1/hz, masses[kind], a, i <= 1.5*hz and 3 or 0)
        if i % (hz/6) == 0 then samples[#samples+1] = {s.nose, s.bank, s.y} end
    end
    return samples
end

local worst = 0
for kind = 1, #models do
    transfer(kind, masses[kind])
    kerb(kind, masses[kind])
    local reference = trace(kind, 240)
    for _, hz in ipairs({30, 60, 120, 144}) do
        for i, sample in ipairs(trace(kind, hz)) do
            for j, value in ipairs(sample) do worst = max(worst, abs(value-reference[i][j])) end
        end
    end
end
assert(worst < 0.0005)

local light = hold(vehicle(1), 1000, 2, 0)
local heavy = hold(vehicle(1), 1500, 2, 0)
close(heavy.nose/light.nose, 1.5, 1e-5)
close(light.wheels[1].load, light.mass*(9.81-2*light.strut.lever/Chassis.axle)/4, 0.01)
require("tests.suspension_render")(vehicle, masses)
print(("PASS suspension | %d models, largest deviation at 30–144 Hz vs 240 Hz %.3f mm"):format(#models, worst*1000))
