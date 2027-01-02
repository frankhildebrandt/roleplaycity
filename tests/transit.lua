package.path = "./?.lua;./?/init.lua;" .. package.path

local Body = require("games.linden.vehicles.coachwork.body")
local transit = require("games.linden.vehicles.transit")
local Mesh = require("tests.transit_mesh")
local curves = require("tests.transit_curves")

local function flush(actual, expected)
    assert(math.abs(actual-expected) < 0.001, ("Expected mount at %.4f, got %.4f"):format(expected,actual))
end

-- Include the shoulder of a steered tyre in the profile swept through each front arch.
local function clearance(g, t, level)
    for s = -1, 1, 2 do
        for axle = -1, 1, 2 do
            local radius = t.radius*(axle < 0 and math.sqrt(1+0.33^2) or 1)
            for i = 0, 47 do
                local angle = i*math.pi/24
                local y, z = t.radius+radius*math.sin(angle), axle*t.axle+radius*math.cos(angle)
                assert(s*g:edge(1,s,y,z) < t.track-t.radius*0.33, t.name .. " blocked wheel well")
            end
            for i = 1, 7 do
                local a, rim = i*math.pi/8, t.radius+0.08
                local y, z = t.radius+rim*math.sin(a), axle*t.axle+rim*math.cos(a)
                assert(s*g:edge(1,s,y,z) > t.track+t.radius*0.33, t.name .. " missing arch")
            end
            if level < 2 then
                local arc = t.radius+(level == 0 and 0.055 or 0.05)
                for i = 0, 23 do
                    local a = (i+0.5)*math.pi/24
                    local y, z = t.radius+arc*math.sin(a), axle*t.axle+arc*math.cos(a)
                    assert(s*g:edge(1,s,y,z) < t.track, t.name .. " polygonal arch")
                end
            end
        end
    end
end

-- Probe the corners as well as the centre of each plate and lens.
local function panel(g, side, x, y, z, w, h)
    flush(g:edge(3,side,x,y), z)
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do flush(g:edge(3,side,x+i*w/2,y+j*h/2), z) end
    end
end

-- The light of a lamp behind curved glass starts at the metal around it.
local function lamp(t)
    local hull = Body.hull(t.cab)
    for _, place in ipairs({{t.lightX,t.lightY,t.lightZ}, t.indicators[1]}) do
        local x, y, z = unpack(place)
        assert(math.abs(hull:wall(hull:across(-1, x), y)[3] - z) < 0.03, t.name .. " shines beside its lamps")
    end
end

local function mounts(g, t)
    if t.cab then lamp(t) end
    for s = -1, 1, 2 do
        panel(g, s, 0,t.plateY,s < 0 and t.frontZ or t.rearZ, 0.52,0.116)
        if not t.cab then panel(g, -1, s*t.lightX,t.lightY,t.lightZ, 0.18,0.052) end
        panel(g, 1, s*t.tailX,t.tailY,t.tailZ, 0.16,0.06)
        for i = -4, 4 do
            for _, h in ipairs({-0.06, 0, 0.06}) do
                flush(g:edge(1,s,t.stripeY+h,t.stripeZ+t.stripeLength*i/8), s*t.stripeX)
            end
        end
        flush(g:edge(2,1,t.roofZ,s*0.49), t.roofY)
    end
end

local function windows(g, t)
    for _, h in ipairs({1.21, 1.28, 1.35}) do
        local y = t.seatY+h
        for _, x in ipairs({t.seatX-0.16, t.seatX, 0, 0.54}) do
            assert(g:edge(3,-1,x,y) > t.seatZ, "Obstructed windscreen")
        end
        assert(g:edge(1,-1,y,t.seatZ) > t.seatX-0.1, "Obstructed driver window")
        assert(g:edge(1,1,y,t.seatZ) < t.seatX+0.1, "Obstructed passenger window")
    end
    if t == transit.bus then
        assert(g:edge(3,-1,0.18,1.25) > 3, "Seats in the centre aisle")
        assert(g:edge(1,1,1.77,-0.87) < 1.05, "Passenger window filled")
    end
end

local function check(spec, budgets)
    local counts = {}
    for level = 0, 2 do
        local g = Mesh.new(spec, level)
        clearance(g, spec, level)
        if level < 2 then
            if not spec.cab then curves(g, level) end
            windows(g, spec)
            mounts(g, spec)
        end
        local wrapped = Mesh.new(spec, level, 0x121667, 0x91e4bf)
        assert(g.colors[spec.paint] and g.colors[spec.accent])
        assert(wrapped.colors[0x121667] and wrapped.colors[0x91e4bf])
        assert(not wrapped.colors[spec.paint] and not wrapped.colors[spec.accent], "Hard-coded paint")
        assert(wrapped.faces == g.faces and g.faces <= budgets[level+1], "Geometry budget exceeded")
        counts[#counts+1] = g.faces
    end
    assert(counts[3] < counts[2]/2 and counts[2] < counts[1]/2)
    print(spec.name .. " triangles per LOD " .. table.concat(counts, " / "))
end

check(transit.truck, {20000, 2700, 400})
check(transit.ambulance, {20500, 2700, 440})
check(transit.bus, {8000, 2350, 350})
-- Every destination must fit the bus at all viewing distances, including the longer return route.
local checked = {}
for _, spot in ipairs(require("games.linden.klint.transit.bus")) do
    local display = spot.display
    if not checked[display] then
        for level = 0, 2 do
            local mesh = Mesh.new(transit.bus, level, display.paint, display.accent, display)
            assert(mesh.faces <= ({8200, 2500, 640})[level+1] and mesh.colors[0x01df9227])
        end
        checked[display] = true
    end
end
print("PASS transit | profiles, normals, wheel wells, sight lines, mounts, wraps and LOD budgets")
