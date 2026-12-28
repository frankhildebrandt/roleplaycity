local loft = require("games.linden.character.accessories.hat_loft")
local Winter = {}
local pi, sin, cos, max = math.pi, math.sin, math.cos, math.max
local sheepskin, leather, bronze = 0xffe6c1, 0x3e2d29, 0xc89258

local function chevrons(mesh, color)
    local lower, upper = {}, {}
    for i = 1, 41 do
        local angle = pi*(i-1)/20
        local x, z = 99*sin(angle), -125*cos(angle)
        local y = 35 + 11*(i%2) - z*0.12
        lower[i], upper[i] = {x, y, z}, {x, y+7, z}
    end
    mesh:strip(lower, upper, color)
end

-- Bend the crown backwards above the cuff. The pompom follows the tip of the knit.
function Winter.pom(mesh, far, yarn, shade, seam, fleece)
    loft(mesh, {
        {30, 66, 87}, {30, 94, 120, shade}, {33, 97, 123, fleece}, {56, 97, 123, yarn},
        {60, 97, 123, fleece}, {65, 94, 120, seam}, {65, 88, 114, shade},
        {93, 88, 109, yarn}, {126, 78, 96, yarn}, {153, 63, 76, yarn},
        {174, 42, 48, yarn}, {188, 0, 0, shade},
    }, far, function(x, y, z, angle)
        local bend = max(0, y-90)/98
        local rib = far and 1 or 1 + 0.008*cos(32*angle)
        return {x*rib + 14*bend^2, y - z*0.12, z*rib + 45*bend^2}
    end, far and 28 or 128)
    mesh:oval(14, 199, 45, 33, 33, 33, fleece, far and 8 or 14)
    if far then return end
    chevrons(mesh, fleece)
    for i = 1, 10 do
        local angle = pi*i/5
        mesh:oval(14 + 23*sin(angle), 190 + 18*(i%2), 45 + 23*cos(angle), 13, 16, 13, fleece, 7)
    end
end

-- Angle the glass and both rims away from the bridge so the goggles wrap the crown.
local function goggles(mesh, far)
    mesh:tube({-22, 87, -113}, {22, 87, -113}, 6, leather)
    for side = -1, 1, 2 do
        local function lens(t) return {side*(37 + t*8), 79 + t*7, -95 - t*21} end
        local sides = far and 10 or 20
        mesh:tube(lens(0), lens(0.82), 37, leather, 35, sides)
        mesh:tube(lens(0.82), lens(1), 35, bronze, 33, sides)
        mesh:tube(lens(1), lens(1.11), 28, 0x203e4a, 27, sides)
        if not far then
            mesh:tube({side*34, 96, -122}, {side*49, 102, -115}, 2.8, 0xa2d5d4, 1.2)
        end
    end
end

function Winter.aviator(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {59, 88, 112}, {38, 91, 114, sheepskin}, {26, 92, 116, sheepskin},
        {26, 95, 119, sheepskin}, {29, 98, 122, sheepskin},
        {34, 98, 122, sheepskin}, {37, 94, 118, shade}, {59, 93, 117, cloth},
        {63, 94, 118, seam}, {78, 91, 115, leather}, {82, 89, 113, seam},
        {105, 78, 101, cloth}, {123, 63, 82, cloth}, {136, 40, 52, cloth}, {142, 0, 0, cloth},
    }, far, function(x, y, z, angle)
        local edge = max(0, 60-y)/34
        local flap = edge * sin(angle)^12
        return {x*(1+0.12*flap), y - z*0.13 - 109*flap - 38*edge*max(0, -cos(angle)), z}
    end, far and 36 or 96)
    goggles(mesh, far)
    for side = -1, 1, 2 do
        mesh:oval(103*side, -8, 0, 6, 18, 18, leather)
        mesh:oval(109*side, -8, 0, 3, 10, 10, bronze, 8)
    end
end

return Winter
