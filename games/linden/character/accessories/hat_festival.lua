local loft = require("games.linden.character.accessories.hat_loft")
local Festival = {}
local pi, sin, cos, max = math.pi, math.sin, math.cos, math.max
local cream, gold, iron = 0xffe6c1, 0xf1ad40, 0x273342

-- Turn the petals and leaves outwards at each point on the elliptical garland.
local function sprig(mesh, far, angle, radius, color)
    local s, c = sin(angle), cos(angle)
    local function point(u, v, out)
        return {(94+out)*s + u*c, 44 + 14*c + v, -(118+out)*c + u*s}
    end
    local heart = point(0, 0, 11)
    local count = far and 10 or 30
    local last
    for i = 0, count do
        local a = 2*pi*i/count
        local open = (0.5 - 0.5*cos(5*a))^0.5
        local r = radius*(0.39 + 0.61*open)
        local petal = point(r*sin(a), r*cos(a), 4+9*open)
        if last then mesh:triangle(heart, last, petal, color) end
        last = petal
    end
    mesh:tube(heart, point(0, 0, 18), radius*0.37, gold, radius*0.27, far and 5 or 10)
    if far then return end
    for _, height in ipairs({29, -18}) do
        local start, tip = point(7, 0, 0), point(34, height, 2)
        local mid = point(22, height/2, 10)
        local upper, lower = point(14, height*0.75, 3), point(28, height*0.25, 4)
        if height < 0 then start, tip = tip, start end
        mesh:triangle(start, upper, mid, 0x61975b)
        mesh:triangle(mid, upper, tip, 0x61975b)
        mesh:triangle(start, mid, lower, 0x38694a)
        mesh:triangle(mid, tip, lower, 0x38694a)
    end
end

function Festival.flowers(mesh, far, petals)
    local green = 0x38694a
    loft(mesh, {
        {34, 67, 87}, {34, 90, 114, green}, {38, 94, 118, green},
        {52, 94, 118, petals}, {55, 90, 114, green}, {55, 67, 87, green},
    }, far, function(x, y, z) return {x, y-z*0.12, z} end)
    for i = 0, 13 do
        local main = i%2 == 0
        sprig(mesh, far, pi*i/7, main and 30 or 22, main and petals or cream)
    end
end

function Festival.lighthouse(mesh, far, paint, shade, _, stripe)
    loft(mesh, {
        {32, 68, 87}, {32, 123, 141, iron}, {41, 123, 141, shade}, {43, 99, 123, iron},
        {82, 91, 112, paint}, {125, 79, 95, stripe}, {164, 64, 75, paint},
        {165, 80, 90, iron}, {173, 80, 90, iron}, {173, 45, 50, shade}, {179, 45, 50, iron},
        {216, 45, 50, 0xffce68}, {216, 56, 61, iron}, {222, 56, 61, iron},
        {246, 8, 8, paint}, {255, 0, 0, iron},
    }, far)
    local last
    for i = 0, 8 do
        local x, z = sin(pi*i/4), -cos(pi*i/4)
        local rail = {78*x, 194, 88*z}
        if last and not far then mesh:tube(last, rail, 2, iron, nil, 4) end
        if i < 8 then
            mesh:tube({45*x, 178, 50*z}, {45*x, 217, 50*z}, 4, iron)
            if not far then mesh:tube({78*x, 172, 88*z}, rail, 2, iron, nil, 4) end
        end
        last = rail
    end
    mesh:oval(0, 104, -104, 13, 14, 5, iron)
    mesh:oval(0, 104, -108, 8, 9, 3, 0x91cfcd)
end

-- A raised shaft separates the two vanes. Close the underside for the opposite profile.
local function plume(mesh, far)
    local front, back
    local steps = far and 5 or 12
    for i = 0, steps do
        local t = i/steps
        local x, y, z = 85 + 24*t, 55 + 158*t - 44*t*t, -46 + 142*t*t
        local r = 20*sin(pi*t)
        local a, b = {x, y+r, z-r}, {x, y-r, z+r}
        local upper = {a, {x+4, y, z}, b}
        local lower = {a, {x-2, y, z}, b}
        if i == 0 or i == steps then
            upper = {a, a, a}
            lower = upper
        end
        if front then
            mesh:strip(front, upper, cream)
            mesh:strip(lower, back, 0xe9c887)
            if not far then mesh:tube(front[2], upper[2], 1.7, gold, nil, 4) end
        end
        front, back = upper, lower
    end
end

-- Lift three sides and leave a point facing forward between the two front folds.
function Festival.tricorn(mesh, far, felt, shade)
    loft(mesh, {
        {31, 68, 87}, {31, 96, 120, shade}, {30, 138, 161, shade}, {31, 177, 201, shade},
        {34, 184, 208, gold}, {41, 184, 208, gold}, {43, 176, 200, gold}, {38, 138, 161, felt},
        {39, 96, 120, felt}, {70, 95, 119, iron}, {103, 87, 107, felt},
        {128, 69, 87, felt}, {142, 41, 53, felt}, {146, 0, 0, felt},
    }, far, function(x, y, z, angle)
        local rim = max(0, math.sqrt((x/96)^2 + (z/120)^2) - 1)/0.82
        local fold = math.abs(sin(1.5*angle))*rim
        local curl = fold*(48*rim + y-35)
        return {x - sin(angle)*curl, y - z*0.05 + 88*fold, z + cos(angle)*curl}
    end, far and 30 or 96)
    plume(mesh, far)
end

-- The two folded broadsides meet at the bow and stern. Keep all 74 triangles at both distances.
function Festival.boat(mesh, _, paper, shade, fold)
    for side = -1, 1, 2 do
        local function row(x, y, w, h, z, center, depth)
            return {{-x*side, y, 0}, {-w*side, h, -z*side}, {0, center, -depth*side},
                    {w*side, h, -z*side}, {x*side, y, 0}}
        end
        local opening = row(62, 33, 47, 33, 64, 33, 82)
        local hull = row(108, 33, 79, 33, 93, 33, 128)
        local lip = row(186, 130, 102, 91, 111, 68, 139)
        local rim = row(193, 139, 103, 99, 114, 75, 141)
        local sail = row(117, 78, 93, 74, 95, 70, 125)
        local peak = {0, 204, -34*side}
        mesh:strip(opening, hull, shade)
        for i = 1, 4 do
            mesh:triangle(hull[i], lip[i], lip[i+1], paper)
            mesh:triangle(hull[i], lip[i+1], hull[i+1], i <= 2 and shade or fold)
            mesh:triangle(sail[i], peak, sail[i+1], i <= 2 and cream or 0xe9c887)
        end
        mesh:strip(lip, rim, fold)
        mesh:strip(rim, sail, shade)
        mesh:triangle(sail[5], peak, {0, 204, 34*side}, cream)
    end
end

return Festival
