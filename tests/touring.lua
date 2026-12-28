package.path = "./?.lua;./?/init.lua;" .. package.path

local Touring = require("games.linden.vehicles.touring")
local Mesh = require("tests.touring_mesh")
local categories = {compact = "Kleinwagen", sedan = "Limousine", wagon = "Kombi"}

local function close(a, b)
    assert(math.abs(a-b) < 1e-5, ("Surface %.5f, expected %.5f"):format(a,b))
end

-- The diagonal of the tyre section bounds its reach at every steering angle.
local function wells(mesh, level, side, axle)
    local s = mesh.spec
    local r = s.radius
    local limit = level == 2 and s.track+0.28*r or s.track-r+0.001
    local reach = level == 0 and r*math.sqrt(1+0.33^2) or r
    local clearance = level == 2 and reach or reach+0.01
    for i = 0, 47 do
        local a = i*math.pi/24
        local dy, dz = math.sin(a), math.cos(a)
        local function sample(radius)
            return mesh:surface(1,r+radius*dy,axle+radius*dz,side)
        end
        for _, d in ipairs({0,0.5*clearance,clearance}) do
            local x = sample(d)
            assert(x < limit, ("%s LOD %d wheel obstructed at %.2f rad, x %.3f"):format(s.name,level,a,x))
        end
        if level < 2 and i <= 24 then
            assert(sample(r+0.066) >= s.track, "Open wheel arch lip")
            assert(sample(0.9*r) > 0, "Missing wheel arch liner")
        end
    end
end

local function mounts(mesh, side)
    local s = mesh.spec
    close(mesh:surface(2,s.roofZ,side*0.244,1),s.roofY)
    for _, x in ipairs({-0.26,0,0.26}) do
        for _, dy in ipairs({-0.058,0,0.058}) do
            close(mesh:surface(3,x,s.plateY+dy,side),side < 0 and -s.frontZ or s.rearZ)
        end
    end
    for dx = -1, 1, 0.5 do
        for dy = -1, 1 do
            close(mesh:surface(3,side*s.lightX+dx*0.09,s.lightY+dy*0.026,-1),-s.lightZ)
            close(mesh:surface(3,side*s.tailX+dx*0.08,s.tailY+dy*0.03,1),s.tailZ)
        end
    end
    for i = -10, 10 do
        for _, dy in ipairs({-0.06,0,0.06}) do
            local x = mesh:surface(1,s.stripeY+dy,s.stripeZ+s.stripeLength*i/20,side)
            assert(x >= s.stripeX-1e-6 and x < s.stripeX+0.005, "Door lettering outside the skin")
        end
    end
end

local function cabin(mesh, level)
    local s = mesh.spec
    for _, height in ipairs({1.176,1.28,1.363}) do
        local y = s.seatY+height
        for _, d in ipairs({-0.1,0,0.1}) do
            assert(mesh:surface(3,s.seatX+d,y,-1) < -s.seatZ, "Blocked windscreen")
            assert(mesh:surface(1,y,s.seatZ+d,-1) < -s.seatX, "Blocked side window")
        end
    end
    for side = -1, 1, 2 do
        local dash = mesh:surface(3,s.seatX+side*0.087,s.seatY+0.927,1,s.seatZ-0.3)
        assert(dash <= s.seatZ-0.612 and dash > s.seatZ-0.75, "Obstructed or missing gauge mount")
        local seat = mesh:surface(3,side*s.seatX,s.seatY+0.8,1,s.seatZ+0.32)
        assert(seat > s.seatZ+0.05, "Missing front seat")
    end
    if level ~= 0 then return end
    -- On the tallest rig the left ball joint is 913 mm forward, plus up to 120 mm of shoe.
    local wall = mesh:surface(3,s.seatX-0.196,s.seatY+0.262,1,s.seatZ-0.55)
    local room = s.seatZ-wall
    assert(room > 1.04 and room < s.axle+s.seatZ-s.radius-0.042, "Footwell reaches into the wheel arch")
end

-- A rounded corner gains more width in its first few centimetres than near the doors.
local function curves(mesh, side)
    local s = mesh.spec
    local function curved(tip, mid, back, label)
        assert(tip > 0 and back > mid and mid-tip > 1.5*(back-mid), label)
    end
    for sign = -1, 1, 2 do
        local z = sign < 0 and s.frontZ or s.rearZ
        local function edge(y, d)
            return mesh:surface(1,y,z-sign*d,side)
        end
        local wing, lip = s.lightY-0.085, s.seatY+0.252
        curved(edge(wing,0.035),edge(wing,0.09),edge(wing,0.145),"Flat fender corner")
        curved(edge(lip,0.005),edge(lip,0.06),edge(lip,0.115),"Flat bumper corner")
    end
    local function roof(drop)
        return mesh:surface(1,s.roofY-drop,s.roofZ,side)
    end
    curved(roof(0.003),roof(0.023),roof(0.043),"Flat roof edge")
end

for _, id in ipairs({"compact","sedan","wagon"}) do
    local s = Touring[id]
    assert(s.name and s.name ~= "" and s.category == categories[id])
    assert(s.smooth > 180/24 and s.smooth < 90, "Invalid smoothing angle")
    local counts = {}
    for level = 0, 2 do
        local mesh = Mesh.new(s)
        s.build(mesh,level)
        counts[level] = mesh.count
        assert(mesh.colors[s.paint] and mesh.colors[s.accent])
        if level < 2 then cabin(mesh,level) end
        for side = -1, 1, 2 do
            wells(mesh,level,side,-s.axle)
            wells(mesh,level,side,s.axle)
            if level < 2 then
                mounts(mesh,side)
                curves(mesh,side)
            end
        end
        local foil = Mesh.new(s)
        s.build(foil,level,0x102030,0xdeddec)
        assert(foil.colors[0x102030] and foil.colors[0xdeddec] and not foil.colors[s.paint])
        assert(foil.count == counts[level])
        s.decal(foil,level,0x00ff17)
        if level < 2 then
            assert(foil.colors[0x00ff17] and foil.count > counts[level])
        else
            assert(foil.count == counts[level])
        end
    end
    assert(counts[0] < 4800 and counts[1] < 1200 and counts[2] < 160)
    assert(counts[1]*2 < counts[0] and counts[2]*2 < counts[1])
    print(("PASS %s | %d / %d / %d triangles"):format(s.name,counts[0],counts[1],counts[2]))
end
