local bill = require("games.linden.character.accessories.hat_bill")
local loft = require("games.linden.character.accessories.hat_loft")
local Hats = {}
local pi, sin, cos, max = math.pi, math.sin, math.cos, math.max
local leather, brass = 0x58392e, 0xc39558

local function crown(x, y, z, angle)
    local ease = 1 + 0.045*sin(angle*2)^2
    return {x*ease, y-z*0.09, z*ease}
end

-- A few uneven replacement stitches cross an old seam on the cuff.
local function darn(mesh, point, color)
    for i = 0, 4 do
        local a = i*0.049
        mesh:tube(point(a, -3+i%2), point(a+0.026, 3+i%3), 0.73, color, 0.52, 5)
    end
end

-- A rolled canvas cuff with a short leather tab and twin rows of worn topstitching.
function Hats.docker(mesh, far, cloth, shade, seam)
    local rows = loft(mesh, {
        {33, 75, 96}, {33, 87, 114, shade}, {28, 91, 118, shade},
        {30, 94, 121, shade}, {34, 96, 123, cloth}, {38, 96, 123, cloth},
        {39, 96, 123, seam}, {58, 95, 122, cloth}, {59, 95, 122, seam},
        {63, 94, 121, cloth}, {65, 92, 119, cloth}, {64, 87, 114, shade},
        {68, 87, 114, shade}, {89, 82, 106, cloth}, {108, 72, 92, cloth},
        {124, 54, 72, cloth}, {134, 33, 45, cloth}, {138, 14, 18, cloth}, {137, 0, 0, cloth},
    }, far, crown)
    if far then return end
    for i = 1, 6 do
        local a, last = (i-0.5)*pi/3
        for _, row in ipairs(rows) do
            local y, w, d = unpack(row)
            if y >= 68 then
                local p = crown(w*sin(a), y, -d*cos(a), a)
                if last then mesh:tube(last, p, 0.85, seam, nil, 4) end
                last = p
            end
        end
    end
    local function tab(a, y, extra)
        return crown((96+extra)*sin(a), y, -(123+extra)*cos(a), a)
    end
    local top, bottom = {}, {}
    for i = 1, 9 do
        local a = 0.50 + i*0.036
        top[i], bottom[i] = tab(a, 61, 2), tab(a, 37, 2)
    end
    mesh:strip(bottom, top, leather)
    for _, a in ipairs({0.58, 0.78}) do
        mesh:tube(tab(a, 49, 1), tab(a, 49, 3.2), 2.8, brass, 2.3, 10)
    end
    darn(mesh, function(a, y) return tab(a-0.98, 39+y, 0.9) end, seam)
end

-- Two side vents sit above the raised band of the flat-topped field cap.
function Hats.patrol(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {34, 71, 93}, {34, 89, 115, shade}, {29, 90, 117, shade},
        {31, 93, 120, cloth}, {35, 93, 120, cloth}, {36, 93, 120, seam},
        {54, 93, 120, cloth}, {56, 93, 120, seam}, {57, 91, 118, shade},
        {79, 90, 116, cloth}, {108, 86, 109, cloth}, {117, 86, 109, seam},
        {119, 86, 109, shade}, {126, 85, 108, cloth}, {130, 81, 104, cloth},
        {132, 75, 98, cloth}, {133, 60, 75, cloth}, {132, 0, 0, cloth},
    }, far, function(x, y, z, angle)
        local slack = 1 + 0.009*sin(7*angle + y*0.09)*max(0, 1-math.abs(y-80)/30)
        return crown(x*slack, y, z*slack, angle)
    end)
    bill(mesh, far, {width = 80, reach = 63, base = 35, slope = 0.09, rise = -3, drop = 9, square = 0.35},
         cloth, seam, shade, seam)
    if far then return end
    darn(mesh, function(a, y)
        a = a+1.05
        return crown(94*sin(a), 51+y, -121*cos(a), a)
    end, seam)
    for sign = -1, 1, 2 do
        for _, z in ipairs({-18, 12}) do
            local y = 91-z*0.09
            mesh:tube({84*sign, y, z}, {90*sign, y, z}, 5, brass, 4.5, 14)
            mesh:tube({90*sign, y, z}, {91*sign, y, z}, 2.8, 0x211c19, 2.8, 12)
        end
    end
end

-- The knit bunches up behind the crown. Keep the two large folds at both distances.
function Hats.slouch(mesh, far, wool, shade, seam)
    loft(mesh, {
        {32, 71, 90}, {32, 90, 117, shade}, {20, 91, 119, shade},
        {22, 94, 121, wool}, {26, 95, 122, wool}, {45, 94, 121, wool},
        {47, 94, 121, seam}, {49, 93, 120, shade}, {56, 96, 123, wool},
        {68, 96, 123, wool}, {78, 93, 120, wool}, {86, 97, 122, wool},
        {101, 96, 119, wool}, {112, 93, 115, wool}, {123, 87, 108, wool},
        {135, 81, 103, wool}, {141, 80, 99, wool}, {147, 78, 93, wool},
        {152, 74, 86, wool}, {157, 69, 78, wool},
        {164, 58, 63, wool}, {170, 45, 50, wool}, {174, 28, 31, wool},
        {177, 14, 15, wool}, {179, 0, 0, shade},
    }, far, function(x, y, z, a)
        local loose = max(0, y-82)/97
        local rib = far and 0 or (0.013-0.004*loose)*cos(32*a+loose*2)
        local curve = 1 + rib + 0.046*sin(a*2)^2
        local ripple = max(0, 1-math.abs(y-80)/32)
        local fold = 6*sin(a*3+0.4)*ripple - max(0, z)*loose*0.10
        local depth = z*curve + 85*sin(pi*loose/2)^2
        local drape = 0.006*max(0, depth-118)^2
        return {x*curve - 19*loose, y - z*0.15 + fold - 18*loose^2 - drape, depth}
    end, far and 28 or 96)
end

-- Telescope crown, rolled felt brim and a pinched grosgrain bow.
function Hats.porkpie(mesh, far, felt, shade, seam)
    local ribbon = 0x31232b
    loft(mesh, {
        {34, 72, 93}, {34, 88, 114, shade}, {29, 90, 117, shade},
        {29, 114, 141, shade}, {32, 123, 150, shade}, {40, 128, 155, felt},
        {49, 129, 156, felt}, {51, 127, 154, seam}, {49, 124, 151, seam},
        {42, 123, 150, felt}, {36, 118, 145, felt}, {34, 111, 138, felt},
        {34, 93, 120, felt}, {37, 93, 120, shade}, {38, 94, 121, ribbon},
        {66, 92, 119, ribbon}, {68, 90, 117, shade}, {115, 86, 113, felt},
        {132, 85, 112, felt}, {140, 81, 108, felt}, {143, 75, 102, felt},
        {141, 69, 96, felt}, {132, 65, 90, felt}, {129, 60, 85, shade},
        {132, 54, 78, felt}, {137, 43, 62, felt}, {138, 0, 0, felt},
    }, far, function(x, y, z, a)
        local pinch = max(0, 1-math.abs(a-0.80)/0.42)*max(0, 1-math.abs(y-132)/40)
        return {x*(1-0.045*pinch), y-z*0.065-4*pinch, z}
    end)
    if far then return end
    for sign = -1, 1, 2 do
        mesh:tube({94, 52, 0}, {94, 52-sign*2, 30*sign}, 6, 0x45323a, 13, 12)
    end
    mesh:oval(99, 52, 0, 5, 11, 6, brass, 12)
    mesh:oval(103, 53, -1, 1.8, 3.7, 2.7, 0x7d532a, 8)
end

return Hats
