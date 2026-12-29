local Camera = require("engine.client.camera")
local Chassis = require("games.linden.vehicles.chassis")
local Figure = require("tests.animation_figure")
local Fleet = require("games.linden.vehicles")
local Rotation = require("games.linden.character.animation.rotation")
local Style = require("games.linden.client")
local sole = require("games.linden.character.animation.soles")
local slope = require("games.linden.vehicles.slope")

local world = {height = function(_, x, z) return 0.076*x-0.123*z end}
local fleet, camera = Fleet.new(world), Camera.new()
local cases, worst = 0, 0

local function view(f, first, trace)
    camera.first = first
    world.trace = function() return trace end
    camera:place(world, Style.viewpoint(camera, f.player, f))
    local x, y, z = f:at("eye_l")
    local a, b, c = f:at("eye_r")
    local eye = camera.eye
    local offset = math.sqrt((eye.x-(x+a)/2)^2 + (eye.y-(y+b)/2)^2 + (eye.z-(z+c)/2)^2)
    if first or trace == 0 then
        assert(camera.inside and offset < 1e-5, "Camera left the rider")
    else
        assert(not camera.inside and offset > 2)
    end
end

-- Undo the vehicle transform on a banked road. Measure the final pose, including footwear.
local function ride(car, index, seat, body, height, cut)
    local f = Figure.new(body, {sitting = true, car = car.id, seat = index}, nil, height, sole(body, cut))
    local p, spec = f.player, car.spec
    p.x, p.z = Chassis.point(car, seat.x, seat.z)
    p.yaw, car.steer = car.yaw, 0.42
    f:apply(1/60)
    fleet:pose(p, f.motion)
    f.ground = f.motion.ground
    local pitch, roll = slope(fleet, car)
    local q = Rotation.euler({}, pitch, car.yaw, roll)
    Rotation.inverse(q, q)
    local function localPoint(x, y, z)
        return Rotation.apply(q, x-car.x, y-car.y, z-car.z)
    end
    local hip, y, z = localPoint(f:at("pelvis"))
    assert(math.abs(hip-seat.x) < 0.01 and math.abs(z-seat.z) < 0.095 and math.abs(y-seat.y-0.56) < 0.1)
    for _, side in ipairs({"r", "l"}) do
        local x, hand, depth = localPoint(f:at("middle_01_" .. side))
        if index == 1 then
            local sign = side == "r" and 1 or -1
            local angle = 0.19-sign*car.steer*0.85
            local dx = x-seat.x - sign*0.168*math.cos(angle)
            local dy = hand-seat.y - 0.955 - 0.158*math.sin(angle)
            local dz = depth-seat.z + 0.45 + 0.057*math.sin(angle)
            worst = math.max(worst, math.sqrt(dx*dx+dy*dy+dz*dz))
        else
            local a, b, c = localPoint(f:at("thigh_" .. side))
            local d, e, g = localPoint(f:at("calf_" .. side))
            local dx, dy, dz = x - (a+0.78*(d-a)), hand - (b+0.78*(e-b)), depth - (c+0.78*(g-c))
            local gap = math.sqrt(dx*dx+dy*dy+dz*dz)
            assert(dy > 0 and gap > 0.082 and gap < 0.135 and math.abs(x-seat.x) < 0.2, "Hand left the lap")
            local elbow = localPoint(f:at("lowerarm_" .. side))
            local span = spec.saloon and 0.216 or 0.246
            assert(math.abs(elbow-seat.x) < span and math.abs(d-seat.x) < span, "Knee or elbow left its place")
            local floor = seat.y + (spec.saloon and 0.028 or spec.floorOffset or 0.205)
            for _, point in ipairs(f:sole(side)) do
                local _, shoe, toe = localPoint(unpack(point))
                assert(shoe > floor-0.005 and shoe < floor+0.04, "Shoe left the floor")
                if seat.z ~= spec.seatZ then assert(seat.z-toe < 0.66) end
            end
        end
    end
    view(f, true, 1)
    view(f, false, 1)
    view(f, false, 0)
    cases = cases+1
end

local seen = {}
for _, car in ipairs(fleet.list) do
    if not seen[car.kind] and not car.spec.cycle then
        car.yaw = 0.48
        seen[car.kind] = true
        for index, seat in ipairs(car.spec.seats) do
            for body = 1, 2 do
                for _, height in ipairs({1, 5, 9}) do
                    for _, cut in ipairs({1, 29, 46}) do ride(car, index, seat, body, height, cut) end
                end
            end
        end
    end
end
assert(worst < 0.04, worst)
print(("PASS seated rigs | %d poses, eye and chase cameras, banked roads, max grip error %.1f mm"):format(cases, worst*1000))
