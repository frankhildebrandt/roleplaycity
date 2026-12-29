local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, slate, steel, ice = 0x121923, 0x384651, 0x8c9fa7, 0xdcf8ff
local navy, dial, lume, orange = 0x071f38, 0x044167, 0xabffcf, 0xff6911

local function strap(mesh, r, fit, at)
    mesh:loft({
        {-12, r-4, r-4}, {-12, r, r, rubber}, {-11, r+1, r+1, slate},
        {-9, r+1, r+1, rubber}, {-8, r+1, r+1, orange}, {8, r+1, r+1, rubber},
        {9, r+1, r+1, orange}, {11, r+1, r+1, rubber}, {12, r, r, slate},
        {12, r-4, r-4, rubber}, {-12, r-4, r-4, rubber},
    }, 48, fit)
    for sign = -1, 1, 2 do
        for i = 1, 6 do
            local a = pi + sign * (25+i*5)/r
            mesh:tube(at(a, -8, .97), at(a, 8, .97), 1.4, slate, nil, 8)
        end
        local x = sign*21
        mesh:tube({x, -13, r-3}, {x, 13, r-3}, 4.5, steel, nil, 16)
        for y = -10, 10, 20 do
            mesh:box(x*.87, y, r+.4, 10, 5, 12, steel)
            mesh:box(x*.87, y, r+6.6, 9.5, 4.5, .6, ice)
        end
    end
    mesh:box(0, -23, r+5, 14, 5, 6, slate)
    mesh:tube({0, -23, r+5}, {0, -28, r+5}, 4.4, steel, nil, 16)
    mesh:tube({0, -27, r+5}, {0, -28.3, r+5}, 4, orange, 3.4, 16)
end

-- A small raised flange frames the recessed dial, leaving room for three moving-hand levels.
local function housing(mesh, r)
    mesh:loft({
        {-1.25, 0, 0}, {-1.25, 20, 20, slate}, {2, 22.8, 22.8, steel}, {6.5, 22.8, 22.8, steel},
        {7, 22.2, 22.2, ice}, {7.4, 22.2, 22.2, rubber}, {8, 23.2, 23.2, slate},
        {11, 23.2, 23.2, steel}, {12, 22, 22, ice}, {12, 16.8, 16.8, navy},
        {11.6, 16.2, 16.2, ice}, {9.3, 16.2, 16.2, slate}, {9.3, 13, 13, navy},
        {9.3, 0, 0, dial},
    }, 60, function(x, level, z) return {x, -z, r+level} end)
    for i = 0, 59 do
        local a = -i*pi/30
        local x, y = cos(a), sin(a)
        if i%2 == 0 then mesh:box(23*x, 23*y, r+9.4, 1, 1.9, 3.1, slate, a) end
        if i%5 == 0 then
            mesh:box(19.4*x, 19.4*y, r+12.1, 3.8, 1.5, .38, i <= 15 and orange or ice, a)
            if i%15 == 0 then
                mesh:box(13.5*x, 13.5*y, r+9.6, 3.9, i == 0 and 3.3 or 2, .65, lume, a)
            else
                mesh:tube({14*x, 14*y, r+9.3}, {14*x, 14*y, r+10}, 1.14, lume, nil, 12)
            end
        elseif i < 15 then
            mesh:box(20.3*x, 20.3*y, r+12.1, 2.45, .81, .38, orange, a)
        else
            mesh:box(15.43*x, 15.43*y, r+9.5, 1, .49, .4, steel, a)
        end
    end
    mesh:tube({19.5, 0, r+12}, {19.5, 0, r+12.8}, 1.45, lume, 1.27, 12)
end

local function hands(mesh, r)
    local function hand(minutes, reach, width, level, color)
        local a, z = -minutes*pi/30, r+level
        local x, y = cos(a), sin(a)
        mesh:box(x*reach*.5, y*reach*.5, z, reach, width, .5, color, a)
        mesh:box(x*reach*.74, y*reach*.74, z+.32, .36*reach, .4*width, .27, lume, a)
    end
    hand(50.75, 9.6, 3, 10.1, ice)
    hand(9, 13, 2.35, 10.96, orange)
    local a = -25*pi/30
    mesh:box(cos(a)*5, sin(a)*5, r+11.77, 20, .62, .42, orange, a)
    mesh:tube({0, 0, r+9.3}, {0, 0, r+12.4}, 1.7, ice, 1.25, 16)
    mesh:oval(11*cos(a), 11*sin(a), r+11.8, 1.27, 1.27, .38, lume, 10)
end

return function(mesh, r, fit, at)
    strap(mesh, r, fit, at)
    housing(mesh, r)
    hands(mesh, r)
end
