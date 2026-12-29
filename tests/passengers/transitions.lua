local Chassis = require("games.linden.vehicles.chassis")
local Figure = require("tests.animation_figure")
local Fleet = require("games.linden.vehicles")
local fleet = Fleet.new({height = function() return 0 end})

local function distance(a, b)
    return math.sqrt((a[1]-b[1])^2 + (a[2]-b[2])^2 + (a[3]-b[3])^2)
end

local function hands(f, device)
    local p, m = f.player, f.motion
    p.state.device = device
    for _ = 1, 48 do
        f:apply(1/60)
        m.ground = f.ground
        fleet:pose(p, m)
        f.ground = m.ground
    end
    return {f:near("middle_01_l")}, {f:near("middle_01_r")}
end

-- Devices must release the correct arms and restore the previous grip, in either seat.
local function ride(car, index, body)
    local seat = car.spec.seats[index]
    local f = Figure.new(body, {})
    local p, m = f.player, f.motion
    p.x, p.z = Chassis.point(car, seat.door.side*(car.spec.halfWidth+0.445), seat.door.z)
    f:apply(1/60)
    p.x, p.z = Chassis.point(car, seat.x, seat.z)
    p.yaw, p.state.sitting, p.state.car, p.state.seat = car.yaw, true, car.id, index
    local left, right = hands(f)
    assert(m.seated == 1 and m.vehicle == car)
    for _, device in ipairs({1, 2, 3, 0}) do
        local a, b = hands(f, device ~= 0 and device or nil)
        local l, r = distance(a, left), distance(b, right)
        assert(device == 2 and l > 0.05 or device ~= 2 and l < 0.01)
        assert(device == 0 and r < 0.01 or device ~= 0 and r > 0.05)
        if device == 2 then
            assert(math.abs(a[2]-b[2]) < 0.012 and math.abs(a[3]-b[3]) < 0.012)
        elseif device == 3 then
            local phone = {m.pose:point("hand_r", unpack(m.hold.mount, 1, 3))}
            local head = {m.pose:point("head", m.pose:pivot("head"))}
            assert(distance(phone, head) < 0.115 and phone[1] > head[1])
        end
    end
    p.x, p.z = p.x+1000, p.z-1000
    p.state.sitting, p.state.car, p.state.seat = false, nil, nil
    f:apply(1/60)
    assert(m.seated == 0 and math.abs(m.x-p.x) < 0.1 and math.abs(m.z-p.z) < 0.1)
end

for body = 1, 2 do
    ride(fleet.list[1], 1, body)
    ride(fleet.list[1], 2, body)
    ride(fleet.list[12], 1, body)
    ride(fleet.list[11], 18, body)
end
print("PASS cabin transitions | driver and passenger hands, handset, tablet and travel")
