package.path = "./?.lua;./?/init.lua;" .. package.path
local cars = require("games.linden.vehicles.utility")
local Probe = require("tests.utility_probe")
local wheels = require("tests.utility_wells")
local curves = require("tests.utility_curves")

local function match(actual, expected, label)
    assert(math.abs(actual-expected) < 1e-5, ("%s at %.4f, expected %.4f"):format(label,actual,expected))
end

local function mounts(g, car)
    for _, x in ipairs({-0.42, 0, 0.42}) do
        match(g:depth(2, 1, car.roofZ, x), car.roofY, "Roof mount")
    end
    for s = -1, 1, 2 do
        local plate = s < 0 and -car.frontZ or car.rearZ
        for _, x in ipairs({-0.251, 0, 0.251}) do
            for _, y in ipairs({-0.056, 0.056}) do
                match(g:depth(3, s, x, car.plateY+y), plate, "Plate mount")
            end
        end
        for _, x in ipairs({-1, 1}) do
            for _, y in ipairs({-1, 1}) do
                match(g:depth(3, -1, s*car.lightX+x*0.089, car.lightY+y*0.025), -car.lightZ, "Headlight")
                match(g:depth(3, 1, s*car.tailX+x*0.079, car.tailY+y*0.029), car.tailZ, "Tail light")
            end
        end
        for i = -10, 10 do
            for _, y in ipairs({-0.06, 0, 0.06}) do
                local x = g:depth(1, s, car.stripeY+y, car.stripeZ+i*car.stripeLength/20)
                assert(x >= car.stripeX-1e-6 and x < car.stripeX+0.005, "Decal clipped by the side panel")
            end
        end
    end
end

local function cabin(g, car)
    local x,y,z = car.seatX,car.seatY,car.seatZ
    for _, h in ipairs({1.177, 1.28, 1.362}) do
        for _, u in ipairs({-0.1, 0, 0.1}) do
            assert(g:depth(3, -1, x+u,y+h) < -z, "Blocked windscreen")
            assert(g:depth(1, -1, y+h,z+u) < -x, "Blocked driver window")
            assert(g:depth(3, 1, x+u,y+h,z) == -math.huge, "Blocked forward view")
            assert(g:depth(1, 1, y+h,z+u,x) == -math.huge, "Blocked side view")
        end
    end
    for s = -1, 1, 2 do
        local dial = g:depth(3, 1, x+s*0.087,y+0.927,z-0.3)
        assert(dial <= z-0.612 and dial >= z-0.82, "Missing dashboard or obstructed dial")
        for a = -1, 1, 2 do
            for i = 0, 16 do
                local t = i*math.pi/16
                local depth = g:depth(1, s, car.radius*(1+0.95*math.sin(t)), a*car.axle+0.95*car.radius*math.cos(t))
                assert(depth > 0 and depth < car.track-car.radius*0.33, "Missing or filled wheel well")
            end
        end
    end
end

for _, id in ipairs({"suv", "pickup", "minivan"}) do
    local car = assert(cars[id])
    local counts = {}
    for level = 0, 2 do
        local g = Probe.new(car, level)
        counts[level+1] = g.count
        assert(g.colors[car.paint] and g.colors[car.accent], "Missing paint or accent")
        if level < 2 then
            cabin(g, car)
            mounts(g, car)
            curves(g, level)
            wheels(g, level)
            if id == "minivan" then
                assert(g:depth(1, 1, 0.828,1.52) > car.stripeX, "Missing sliding door rail")
                for s = -1, 1, 2 do
                    for _, start in ipairs({-0.62, 0.32, 1.278}) do
                        local z = g:depth(3, 1, s*0.43,car.seatY+1.2,start+0.4)
                        assert(z > start, "Missing seat row")
                    end
                end
            end
        end
        if id == "pickup" then
            for _, z in ipairs({1.09,1.65,2.24}) do
                local bed = g:depth(2, 1, z, 0)
                assert(bed > 0.6 and bed < 0.95, "Load bed missing or covered")
            end
        end
    end
    local wrap = Probe.new(car, 0, 0x7f338e, 0xcca82a)
    assert(wrap.colors[0x7f338e] and wrap.colors[0xcca82a] and wrap.count == counts[1])
    assert(counts[1] < 6000 and counts[2] < 1400 and counts[3] < 260)
    print(("%s body triangles %s"):format(car.name, table.concat(counts, " / ")))
end
