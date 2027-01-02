package.path = "./?.lua;./?/init.lua;" .. package.path
local cars = require("games.linden.vehicles.utility")
local shapes = require("games.linden.vehicles.doors.shapes")
local Probe = require("tests.utility_probe")
local near = {}

-- Both distances that show windows stay within the collision size and leave the bed open.
for id, car in pairs(cars) do
    near[id] = Probe.new(car, 0)
    Probe.new(car, 1)
end

-- The load lies on the floor of the bed, between the housings of the wheels and behind a closed tailgate.
local pickup, bed = cars.pickup, cars.pickup.coach.bed
for level = 0, 1 do
    local g = Probe.new(pickup, level)
    for z = bed.front + 0.15, bed.rear - 0.05, 0.1 do
        for x = -0.5, 0.5, 0.25 do
            local floor = g:depth(2, 1, z, x)
            assert(floor >= bed.floor - 1e-6 and floor < bed.floor + 0.02, "The bed is covered or has a hole")
        end
    end
    for side = -1, 1, 2 do
        local wheel = g:depth(2, 1, pickup.axle, side*(bed.side + bed.wheel)/2)
        assert(wheel > 2*pickup.radius + 0.05, "A rear wheel reaches into the bed")
    end
    assert(g:depth(3, 1, 0.3, 1.1) > bed.rear + 0.05, "The tailgate is missing")
end

-- Three rows of seats and a sliding door on each side.
local van = near.minivan
for side = -1, 1, 2 do
    for _, row in ipairs({-0.62, 0.32, 1.278}) do
        assert(van:depth(3, 1, side*0.43, cars.minivan.seatY + 1.2, row + 0.4) > row, "Missing seat row")
    end
end
local doors = shapes[cars.minivan]
assert(#doors == 4 and doors[1].way == "hinge" and doors[2].way == "slide" and doors[4].way == "slide")
print("PASS utility | collision size, open bed, tailgate, seat rows and sliding doors")
