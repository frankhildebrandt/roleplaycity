local strap = require("games.linden.character.accessories.kaizeug.strap")
local ink, slate, mint, ember = 0x182338, 0x354459, 0x54ddcd, 0xff8051
local rubber, glass = 0x101524, 0x144956

-- Fold the cheek wings to the pivots. The return around the chin is shallower on the shorter rig.
local function shell(mesh, width, reach, height, far)
    local previous, inside
    for _, row in ipairs({
        {-163, 0.63, 53}, {-157, 0.70, 46, ember}, {-137, 0.84, 26, ink},
        {-128, 0.89, 15, slate}, {-119, 0.91, 13, ink}, {-81, 0.98, 9, ink},
        {-52, 1, 0, slate}, {-43, 1, 0, ink}, {44, 1, 0, ink}, {65, 0.97, 8, slate},
        {96, 0.87, 30, ink}, {111, 0.74, 56, slate}, {115, 0.69, 68, ink},
    }) do
        local y, scale, back, color = unpack(row)
        local line, lining = {}, {}
        local function add(x, d)
            line[#line+1] = {width*x*scale, y*height, d}
            lining[#lining+1] = {(width-4)*x*scale, y*height, d+4}
        end
        local depth = back-reach
        local wing = -58-0.0025*y*y
        add(-1, wing)
        add(-0.97, depth*0.62+wing*0.38)
        add(-0.80, depth+17)
        add(-0.64, depth)
        add(0.64, depth)
        add(0.80, depth+17)
        add(0.97, depth*0.62+wing*0.38)
        add(1, wing)
        if previous then
            mesh:strip(previous, line, color)
            mesh:strip(lining, inside, rubber)
            for _, j in ipairs({1, #line}) do
                local a, b = {previous[j], inside[j]}, {line[j], lining[j]}
                if j == 1 then a, b = b, a end
                mesh:strip(a, b, slate)
            end
        else
            mesh:strip(lining, line, rubber)
        end
        previous, inside = line, lining
    end
    mesh:strip(previous, inside, ink)
    if not far then
        for i = 1, 3 do
            mesh:box(0, -height*(61+9*i), -reach+1+i*3, 108-i*9, 3.5, 10, rubber)
        end
    end
end

return function(mesh, look, far)
    local female = look.body == 2
    local reach = female and (look.profile == 2 and 197 or 207) or 222
    local width = (female and 100 or 106)+1.6*math.max(0, 5-look.shape)
    local height = female and 0.92 or 1
    strap(mesh, look, far, {width, 18, -78}, {-width, 18, -78}, 27, 14, slate, ember)
    shell(mesh, width, reach, height, far)
    mesh:box(0, 0, -reach, 141, 91, 12, rubber)
    mesh:box(0, 0, -reach-7, 128, 79, 6, mint)
    mesh:box(0, 0, -reach-10, 124, 75, 4, ink)
    mesh:box(0, -3, -reach-13, 110, 53, 3, glass)
    mesh:box(0, 30, -reach-13, 82, 6, 3, rubber)
    for sign = -1, 1, 2 do
        local function pivot(r, start, stop, color)
            mesh:tube({(width+start)*sign, 18, -79}, {(width+stop)*sign, 18, -79},
                      r, color, r-1, far and 10 or 24)
        end
        pivot(20, -14, 5, rubber)
        pivot(16, 5, 10, ember)
        pivot(10, 10, 15, slate)
        if not far then
            for y = -1, 1 do mesh:box((width+15)*sign, 18+5*y, -79, 3, 2, 12, ink) end
            mesh:box(55*sign, 30, -reach-14, 5, 5, 3, ember)
        end
    end
    if far then return end
    for _, x in ipairs({-36, -22}) do
        mesh:box(x, -3, -reach-15, x == -36 and 10 or 4, 50, 1, 0x266a74, -0.31)
    end
    mesh:tube({-62, 48, -reach-4}, {62, 48, -reach-4}, 5, slate, nil, 10)
    for _, x in ipairs({-51, 51}) do
        mesh:tube({x-6, 48, -reach-4}, {x+6, 48, -reach-4}, 5.5, ember)
    end
end
