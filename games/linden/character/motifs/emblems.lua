local Draw = require("games.linden.character.motifs.draw")
local fill, stripe, dot, arc, mirror = Draw.fill, Draw.stripe, Draw.dot, Draw.arc, Draw.mirror

-- Emblems for the chest and the back, drawn 220 millimetres wide around their middle.
local Emblems = {}

function Emblems.raven()
    local list = {
        fill({{-111, -55, -47}, {-94, -71, -15}, {-70, -93, 13}, {-45, -108, 27}, {-18, -109, 48}, {9, -82, 61},
            {40, -68, 42}, {73, -55, 17}, {119, -107, -66}}),
        fill({{-71, 41, 65}, {-59, 27, 89}, {-45, 17, 107}, {-34, 18, 123}}, nil, 10),
        fill({{-36, 16, 79}, {2, 11, 69}, {28, 6, 49}}, nil, 11),
        dot(68, -55, 7, "metal", 17),
    }
    for i = 0, 3 do
        list[#list + 1] = stripe({{-64 + 20 * i, -59 + 13 * i}, {-83 + 20 * i, -11 + 12 * i},
            {-97 + 21 * i, 31 + 16 * i}}, 6, "seam", 15)
    end
    return list
end

function Emblems.guitar()
    local list = {
        fill({{-49, -74, -70}, {-18, -64, -32}, {3, -56, 1}, {41, -80, 46}, {61, -94, -37}, {96, -109, -78}}, nil, 10),
        fill({{-12, -9, -4}, {28, -21, 21}, {69, -25, 52}, {79, 10, 61}, {88, 52, 73}}, nil, 11),
        stripe({{-62, 54}, {77, -88}}, 15, "metal", 15), stripe({{65, -77}, {102, -107}}, 21, nil, 17),
    }
    for d = 10, 62, 13 do
        list[#list + 1] = stripe({{d - 6, -d - 14}, {d + 6, -d - 2}}, 4, "seam", 18)
    end
    return list
end

function Emblems.hourglass()
    local list = {}
    for _, y in ipairs({-96, 96}) do list[#list + 1] = stripe({{-91, y}, {91, y}}, 16, "metal", 12) end
    for _, side in ipairs({-1, 1}) do
        list[#list + 1] = stripe({{side * 85, -89}, {side * 85, 89}}, 12)
        list[#list + 1] = stripe({{side * 61, -87}, {side * 52, -45}, {side * 8, 0}, {side * 52, 45}, {side * 61, 87}}, 9, "metal", 13)
    end
    list[#list + 1] = fill({{-49, -40, 40}, {-31, -27, 27}, {-8, -2, 2}}, nil, 17)
    list[#list + 1] = fill({{53, -2, 2}, {78, -47, 47}}, nil, 17)
    return list
end

function Emblems.ram()
    local list = {fill({{-70, -11, 11}, {-50, -49, 49}, {-13, -61, 61}, {13, -48, 48}, {39, -33, 33}, {78, -27, 27},
        {91, -13, 13}}, nil, 14)}
    for _, side in ipairs({-1, 1}) do
        list[#list + 1] = stripe({{side * 31, -39}, {side * 72, -80}, {side * 114, -61}, {side * 125, -5},
            {side * 97, 30}, {side * 76, 11}}, 23, "metal", 9)
        list[#list + 1] = stripe({{side * 45, -16}, {side * 22, -1}}, 15, "seam", 20)
        list[#list + 1] = stripe({{side * 11, 51}, {side * 14, 71}}, 8, "seam", 20)
    end
    return list
end

function Emblems.lightning()
    return {
        fill({{-126, 16, 63}, {-86, -11, 35}, {-57, -30, 16}, {-23, -53, 1}, {11, -78, -8}}, nil, 13),
        fill({{-20, -23, 71}, {11, -8, 44}, {50, -23, 13}, {87, -36, -19}, {121, -53, -48}}, nil, 14),
    }
end

function Emblems.wave()
    local list = {
        fill({{-82, -19, 21}, {-74, -45, 50}, {-54, -62, 68}, {-46, -70, 31}, {-30, -76, 11}, {-8, -85, 5},
            {11, -96, 14}, {24, -109, 43}, {39, -122, 99}}),
        stripe({{-92, 12}, {-67, -11}, {-45, -43}, {-16, -58}, {17, -63}}, 8, "seam", 13),
        dot(62, -6, 24), dot(89, -43, 9), dot(106, -24, 6),
    }
    for _, level in ipairs({56, 82}) do
        local points = {}
        for i = 0, 12 do
            local x = -110 + 220 * i / 12
            points[i + 1] = {x, level + 9 * math.sin(x * 0.054)}
        end
        list[#list + 1] = stripe(points, 12)
    end
    return list
end

function Emblems.moth()
    local list = {}
    for _, side in ipairs({-1, 1}) do
        list[#list + 1] = fill(mirror({{-77, 105, 121}, {-64, 75, 120}, {-44, 41, 113}, {-18, 12, 107}, {4, 17, 83},
            {15, 26, 51}}, side))
        list[#list + 1] = fill(mirror({{18, 22, 65}, {30, 18, 86}, {55, 33, 75}, {76, 58, 68}, {103, 71, 76}}, side))
        list[#list + 1] = stripe({{32 * side, -6}, {72 * side, -33}, {97 * side, -55}}, 9, "seam", 13)
        list[#list + 1] = dot(75 * side, -24, 13, "metal", 16)
        list[#list + 1] = stripe({{5 * side, -34}, {18 * side, -60}, {44 * side, -78}}, 6, "metal")
    end
    list[#list + 1] = fill({{-38, -7, 7}, {-14, -12, 12}, {15, -9, 9}, {57, -3, 3}}, "seam", 10)
    return list
end

function Emblems.record()
    return {
        arc(88, 14, 286, 19), arc(61, 58, 269, 8, "seam"), arc(41, 125, 322, 6, "seam"), dot(0, 0, 19),
        stripe({{114, -90}, {93, -20}, {56, 13}}, 12, "metal"), stripe({{66, 3}, {40, 25}}, 25), dot(114, -90, 11),
    }
end

function Emblems.fox()
    local list = {fill({{65, -19, 19}, {84, -12, 12}, {98, -3, 3}}, "metal", 13)}
    for _, side in ipairs({-1, 1}) do
        list[#list + 1] = fill(mirror({{-104, 83, 87}, {-72, 54, 95}, {-41, 23, 104}, {-8, 41, 108}}, side))
        list[#list + 1] = fill(mirror({{-51, 3, 46}, {-28, 5, 65}, {-3, 16, 118}, {18, 22, 88}, {56, 10, 52},
            {92, 4, 10}}, side), nil, 9)
        list[#list + 1] = stripe({{side * 58, -45}, {side * 81, -74}}, 10, "seam", 15)
        list[#list + 1] = stripe({{side * 26, 23}, {side * 72, -3}}, 10, "seam", 15)
        list[#list + 1] = dot(47 * side, 8, 6, "metal", 19)
    end
    return list
end

function Emblems.anchor()
    local list = {
        arc(17, 0, 360, 9, "metal", 13), stripe({{0, -72}, {0, 92}}, 17), stripe({{-44, -52}, {44, -52}}, 13, "metal", 14),
        stripe({{-88, 28}, {-76, 62}, {-44, 88}, {0, 99}, {44, 88}, {76, 62}, {88, 28}}, 17, nil, 10),
    }
    for i = 1, #list[1].left, 2 do
        list[1].left[i + 1], list[1].right[i + 1] = list[1].left[i + 1] + 0.091, list[1].right[i + 1] + 0.091
    end
    for _, side in ipairs({-1, 1}) do
        list[#list + 1] = fill(mirror({{4, 84, 90}, {24, 68, 108}, {42, 62, 114}}, side), nil, 13)
    end
    return list
end

function Emblems.star()
    local list = {}
    for i = 0, 4 do
        local angle = math.rad(72 * i)
        local function turn(x, y)
            return {x * math.cos(angle) - y * math.sin(angle), x * math.sin(angle) + y * math.cos(angle)}
        end
        list[#list + 1] = Draw.facet({turn(0, 0), turn(0, -104)}, {turn(0, 0), turn(24, -33)}, nil, 9)
        list[#list + 1] = Draw.facet({turn(0, 0), turn(0, -104)}, {turn(0, 0), turn(-24, -33)}, nil, 14)
    end
    return list
end

return Emblems
