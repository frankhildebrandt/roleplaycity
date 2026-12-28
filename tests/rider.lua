local Figure = require("tests.animation_figure")
local Rotation = require("games.linden.character.animation.rotation")
local sole = require("games.linden.character.animation.soles")
local cycles = require("games.linden.vehicles.cycles")
local ride = require("games.linden.vehicles.rider")
local sin, cos, abs = math.sin, math.cos, math.abs
local worstHand, worstFoot, count = 0, 0, 0

local function length(x, y, z)
    return math.sqrt(x*x + y*y + z*z)
end

-- Undo the vehicle transform on a point from the finished rig, independently of Chassis.mount.
local function frame(f, car, pitch, roll)
    local q = Rotation.euler({}, pitch, car.yaw, roll)
    Rotation.inverse(q, q)
    return function(...)
        local x, y, z = f:at(...)
        return Rotation.apply(q, x-car.x, y-car.y, z-car.z)
    end
end

-- The knuckle is above and in front of the bar. The fingers and thumb must wrap opposite sides.
local function grip(at, spec, steer, side, sign)
    local c, s = cos(steer), sin(steer)
    local function onBar(joint)
        local x, y, z = at(joint .. side)
        z = z - spec.handleZ
        return c*x + s*z - sign*spec.gripX, y - spec.gripY, c*z - s*x + spec.handleZ - spec.gripZ
    end
    local x, y, z = onBar("middle_01_")
    local _, _, finger = onBar("middle_02_")
    local _, below = onBar("middle_03_")
    local _, _, thumb = onBar("thumb_02_")
    local error = length(x, y-0.024, z+0.023)
    assert(error < 0.001 and finger < -0.024 and below < -0.018 and thumb > 0.025, "Griff verloren")
    worstHand = math.max(worstHand, error)
end

local function shoe(at, spec, crank, side, foot)
    local sign = foot.sign
    local knee, _, depth = at("calf_" .. side)
    local _, _, hip = at("thigh_" .. side)
    local _, _, ankle = at("foot_" .. side)
    assert(sign*knee > 0 and depth < (hip+ankle)/2, "Knie knickt seitlich oder nach hinten weg")
    local soleY = -foot.sole.thickness
    local x, y, z = at("ball_" .. side, soleY)
    local u, v, w
    if spec == cycles.bike then
        u = sign*spec.pedalX
        v = spec.crankY + sign*spec.crankRadius*cos(crank) + 0.012
        w = spec.crankZ + sign*spec.crankRadius*sin(crank)
        local _, toe = at("ball_" .. side, soleY, -foot.sole.tip)
        assert(abs(toe-y) < 0.001, "Schuhspitze kippt durch das Pedal")
    elseif spec == cycles.motorbike then
        u, v, w = sign*0.245, 0.345, 0.155
    else
        local ax, ay, az = at("foot_" .. side, foot.heelY, foot.heelZ)
        local bx, by, bz = at("ball_" .. side, soleY, -foot.sole.tip)
        assert(abs(ay-by) < 0.001, "Sohle steht schief")
        x, y, z = (ax+bx)/2, (ay+by)/2, (az+bz)/2
        if spec == cycles.scooter then
            u, v, w = sign*0.035, 0.165, sign*0.145
        else
            u, v, w = sign*0.135, 0.245, -0.21
        end
    end
    local error = length(x-u, y-v, z-w)
    assert(error < 0.001, "Fuß verfehlt die Auflage")
    worstFoot = math.max(worstFoot, error)
end

local function eyes(f)
    local m = f.motion
    local x, y, z = f:at("eye_l")
    local a, b, c = f:at("eye_r")
    assert(length((x+a)/2-m.eyeX, (y+b)/2-m.ground-m.eyeY, (z+c)/2-m.eyeZ) < 0.001)
end

-- Joining mid-ride, steering both ways and pedalling through both dead centres on a cambered road.
local function circuit(body, height, spec, cut)
    local f = Figure.new(body, {sitting = true, car = 1}, nil, height, sole(body, cut))
    local car = {x = 127.5, y = 12.3, z = -44.7}
    for i = 0, 72 do
        local a = i*math.pi/36
        local pitch, roll = 0.16*cos(a), -0.38*sin(a)
        car.yaw, car.steer, car.crank = a + 0.4, 0.62*sin(a), -a
        f:apply(1/60)
        ride(nil, car, f.motion, spec, pitch, roll)
        f.ground = f.motion.ground
        eyes(f)
        local at = frame(f, car, pitch, roll)
        local _, hip = at("pelvis")
        local above = hip - spec.seatY
        if spec == cycles.scooter then
            assert(above > 0.74, "Fahrer sitzt auf dem E-Scooter")
        else
            assert(above > 0.53 and above < 0.60, "Sitz verfehlt")
        end
        for j, side in ipairs({"l", "r"}) do
            local foot = f.motion.gait.feet[j]
            local x, _, _, w = f.pose:orientation("ball_" .. side)
            assert(math.abs(2*math.atan2(x, w)) < 0.72001, "Zehen am Pedal überstreckt")
            grip(at, spec, car.steer, side, foot.sign)
            shoe(at, spec, car.crank, side, foot)
            count = count + 1
        end
    end
end

for _, spec in ipairs({cycles.bike, cycles.scooter, cycles.moped, cycles.motorbike}) do
    for body = 1, 2 do
        for height = 1, 9 do
            circuit(body, height, spec)
            circuit(body, height, spec, height%2 == 0 and 1 or 2)
            circuit(body, height, spec, 29)
            circuit(body, height, spec, 46)
        end
    end
end
print(("PASS Fahrerhaltung | je %d Kontakte, größter Versatz Griff %.4f mm, Sohle %.4f mm")
    :format(count, worstHand*1000, worstFoot*1000))
