local Parts = require("games.linden.character.accessories.lotfaden.parts")
local bead, leaf = Parts.bead, Parts.leaf
local gold, shine, bronze = 0xe59a33, 0xffe491, 0x9e5422
local silver, white = 0x9fb7c3, 0xefffff
local ink, pink, aqua = 0x161427, 0xff408e, 0x47eee4

local function drop(mesh, point, _, right, far)
    mesh:tube(right, point(0, 10, 0), 4, silver, 5, 12)
    mesh:tube(point(0, 6, 0), point(0, 9, 0), 6, white, 6.5, 12)
    mesh:loft({
        {8, 0, 0}, {10, 6, 4, 0xffd460}, {19, 10, 6, 0xff9920},
        {25, 8, 4, 0xd35412}, {30, 0, 0, 0x952f14},
    }, far and 6 or 10, function(x,y,z) return point(x+y*.095-1, y, z) end)
    if far then return end
    mesh:tube(point(-2, 14, 4.7), point(-4, 19, 5.4), .65, 0xffee91, 1)
    bead(mesh, point(-3.7, 21.5, 4.7), .92, 0xffcc48, 8)
end

-- A stepped pressing gives the record real grooves and a centre hole. The stylus rides the outer one.
local function record(mesh, point, _, right, far)
    mesh:tube(right, point(0, 7, 0), 3.2, silver, 2.4, 10)
    local function disc(x, out, z) return point(x, 24-z, out) end
    local rim, groove = 0x474559, 0x373453
    local profile = {{-1.6, 1.8, 1.8}, {-1.6, 18.6, 18.6, ink}, {0, 19.5, 19.5, silver},
                     {1.6, 18.6, 18.6, rim}}
    if not far then
        for r = 17, 9, -2 do
            profile[#profile+1] = {1.6, r, r, ink}
            profile[#profile+1] = {1.3, r-.42, r-.42, groove}
        end
    end
    profile[#profile+1] = {1.6, 7.3, 7.3, ink}
    profile[#profile+1] = {2, 6.6, 6.6, aqua}
    profile[#profile+1] = {2, 2, 2, pink}
    profile[#profile+1] = {1.6, 1.8, 1.8, white}
    profile[#profile+1] = {-1.6, 1.8, 1.8, silver}
    mesh:loft(profile, far and 16 or 40, disc)
    if far then return end
    local pivot, elbow = point(13, 14, 3), point(11, 30, 3.5)
    bead(mesh, pivot, 2.8, silver)
    mesh:tube(pivot, elbow, 1.1, white, nil, 8)
    mesh:tube(elbow, point(7, 34, 3.5), 1.4, silver)
    mesh:tube(point(8, 33, 3.5), point(6, 35, 3.5), 2.1, aqua)
end

local function bee(mesh, point)
    local function body(x, y, z) return point(10+x+y*.27, 14+y, 3+z) end
    mesh:loft({
        {-5, 0, 0}, {-2, 4.8, 3.7, gold}, {1, 5, 4, ink}, {4, 4.5, 3.7, shine},
        {6, 3.6, 3, ink}, {8, 2, 2, gold}, {10, 0, 0, ink},
    }, 12, body)
    bead(mesh, body(0, -6, 0), 3.2, ink)
    for sign = -1, 1, 2 do
        leaf(mesh, body, 0, -3, sign*12, -5, 3.5, 0xd3f9ff, shine)
        mesh:tube(body(sign, -8, 0), body(sign*3, -11, 0), .54, bronze)
    end
end

-- Six hollow, bevelled cells meet along their flats. One holds a speck of comb honey.
local function comb(mesh, point, left, right, far)
    mesh:tube(left, point(-25, 3, 0), 1.7, shine)
    mesh:tube(right, point(25, 3, 0), 1.7, shine)
    for row = 0, 2 do
        for x = -18+9*row, 18-9*row, 18 do
            local y = 6+15.59*row
            mesh:loft({
                {-1.4, 8.15, 8.15}, {-1.4, 10.4, 10.4, bronze}, {.9, 10.4, 10.4, gold},
                {1.5, 9.7, 9.7, shine}, {1.5, 8.15, 8.15, gold}, {-1.4, 8.15, 8.15, bronze},
            }, 6, function(u, out, v) return point(x+u, y-v, out) end)
        end
    end
    mesh:tube(point(-9, 21.6, -1), point(-9, 21.6, 2.1), 8.6, 0xed7519, 7.3, 6)
    mesh:tube(point(-9, 21.6, 2.1), point(-9, 21.6, 3.8), 7.3, 0xffbe35, 4, 6)
    if not far then bee(mesh, point) end
end

local function laurel(mesh, point, left, right, far)
    for sign = -1, 1, 2 do
        local last = sign < 0 and left or right
        for i = 3, 0, -1 do
            local x, y = 9*i*sign, 22-2*i*i
            local p = point(x, y, 0)
            mesh:tube(last, p, 1.65, 0xf1ad71, nil, 8)
            last = p
            if i > 0 then
                leaf(mesh, point, x, y, sign*14, 6, 5.1, 0x177762, not far and shine)
                leaf(mesh, point, x, y, sign*2, -15, 4.5, 0x54ba86, not far and shine)
                if not far then bead(mesh, point(x, y, 1.5), 2.6, 0xfff8ec, 10) end
            end
        end
    end
    mesh:tube(point(0, 20, 0), point(0, 32, 0), 2.5, shine, 1.6, 10)
    bead(mesh, point(0, 36, 0), 7.8, 0xfff2de, far and 8 or 16)
end

return {[9] = drop, [10] = record, [11] = comb, [12] = laurel}
