local Mesh = require("games.linden.character.accessories.mesh")
local rubber, buckle, metal = 0x162831, 0x475559, 0x9cadb1
local yellow, trim = 0xf9b52e, 0x129d98

-- Fit the bottle to the backplate. The two retaining bands and the hand wheel are visible from behind.
return Mesh.cached(function(mesh, look, far)
    if look.body == 2 then mesh:scale(0.93, 0.94, 0.95) end
    mesh:box(0, -20, 130, 248, 444, 74, rubber)
    mesh:box(0, -74, 136, 316, 163, 67, buckle)
    local sides = far and 8 or 16
    mesh:loft({
        {-310,0,0}, {-310,76,76,rubber}, {-305,91,91,rubber}, {-245,91,91,rubber},
        {-242,88,88,buckle}, {-158,88,88,yellow}, {-158,92,92,rubber}, {-118,92,92,rubber},
        {-118,88,88,buckle}, {-67,88,88,yellow}, {-46,88,88,trim}, {-37,88,88,0xeaf0dc},
        {68,88,88,yellow}, {68,92,92,rubber}, {108,92,92,rubber}, {108,88,88,buckle},
        {165,88,88,yellow}, {194,81,81,yellow}, {213,66,66,yellow}, {228,40,40,metal},
        {230,26,26,metal}, {260,25,25,buckle}, {260,0,0,rubber},
    }, sides, function(x,y,z) return {x,y,z+237} end)
    mesh:tube({-50,254,237}, {58,254,237}, 16, metal)
    mesh:tube({40,254,237}, {78,254,237}, 27, rubber, nil, 8)
    for side = -1, 1, 2 do
        local x = side*124
        mesh:tube({x,120,121}, {x,196,37}, 33, rubber)
        mesh:tube({x,196,37}, {x,177,-73}, 31, rubber)
        mesh:tube({x,177,-73}, {x,57,-152}, 29, rubber)
        mesh:tube({x,57,-152}, {x,-71,-137}, 27, rubber)
        mesh:tube({x,-71,-137}, {x*1.3,-93,0}, 28, rubber)
        mesh:tube({x*1.3,-93,0}, {x,-86,131}, 28, rubber)
        if not far then
            mesh:box(x, 50, -172, 49, 61, 25, buckle)
            mesh:box(x, 52, -186, 36, 16, 7, yellow)
            mesh:tube({x,78,-171}, {x,146,-122}, 7, trim)
            mesh:box(side*107, -75, 169, 31, 85, 23, trim)
        end
    end
    if far then return end
    mesh:tube({-38,254,237}, {-90,248,203}, 11, rubber)
    mesh:tube({-90,248,203}, {-114,207,127}, 11, rubber)
    mesh:tube({-114,207,127}, {-114,156,79}, 11, rubber)
    mesh:tube({0,251,238}, {91,254,206}, 10, rubber)
    mesh:tube({91,254,206}, {148,210,111}, 10, rubber)
    mesh:tube({148,210,111}, {140,166,63}, 10, rubber)
    mesh:tube({0,247,241}, {0,247,280}, 20, metal, nil, 12)
    for _, y in ipairs({-139,88}) do
        mesh:box(0, y, 328, 48, 32, 13, metal)
        mesh:box(0, y, 335, 30, 17, 7, buckle)
    end
    for i = -1, 1 do mesh:box(i*16, 8, 325, 10, 45, 5, rubber, -0.5) end
end)
