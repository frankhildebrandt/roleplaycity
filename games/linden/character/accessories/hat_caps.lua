local bill = require("games.linden.character.accessories.hat_bill")
local loft = require("games.linden.character.accessories.hat_loft")
local Caps = {}
local sin, cos, max, min = math.sin, math.cos, math.max, math.min
local leather, gold = 0x25212a, 0xe7b963

function Caps.skipper(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {30, 68, 87}, {30, 91, 117, leather}, {35, 92, 118, leather}, {54, 92, 118, shade},
        {58, 93, 119, leather}, {66, 107, 133, cloth}, {91, 113, 141, cloth},
        {105, 113, 141, seam}, {110, 110, 138, shade}, {123, 92, 116, cloth},
        {134, 62, 78, cloth}, {137, 0, 0, cloth},
    }, far, function(x, y, z)
        local puff = max(0, y-58)/79
        return {x, y - z*(0.095 + 0.13*puff), z - 10*puff}
    end)
    bill(mesh, far, {width = 84, reach = 49, rise = -6, drop = 2}, leather, 0x564744, leather)
    local last
    local steps = far and 8 or 20
    for i = 0, steps do
        local angle = 1.32*(2*i/steps-1)
        local x, z = 94*sin(angle), -122*cos(angle)
        local p = {x, 50 - z*0.04, z}
        if last then mesh:tube(last, p, 3.2, gold, nil, 5) end
        if i == 0 or i == steps then mesh:oval(x, p[2], z, 6, 9, 9, gold) end
        last = p
    end
end

function Caps.beret(mesh, far, felt, shade)
    loft(mesh, {
        {30, 67, 87}, {30, 90, 116, leather}, {40, 90, 116, leather}, {43, 95, 119, shade},
        {55, 112, 132, felt}, {73, 123, 140, felt}, {90, 121, 136, felt},
        {114, 105, 118, felt}, {135, 80, 90, felt}, {145, 44, 49, felt}, {148, 0, 0, felt},
    }, far, function(x, y, z)
        local slouch = min(1, max(0, (y-41)/34))
        return {x - 17*slouch, y - z*0.085 + x*0.23*slouch, z}
    end)
    mesh:tube({-17, 146, 0}, {-11, 163, 2}, 5, felt, 3.5, 8)
end

-- Run one strip from the back over the apex to the front, just above the panel seams.
local function stripe(mesh, rows, shape, width, color)
    local last
    for side = 1, -1, -2 do
        local first, finish = 3, #rows-1
        while rows[finish][2] < width do finish = finish - 1 end
        if side < 0 then first, finish = finish, first end
        for i = first, finish, side do
            local y, w, d = unpack(rows[i])
            local z = side*(d*math.sqrt(1-(width/w)^2) + 1.4)
            local line = {shape(-width, y+1.4, z), shape(width, y+1.4, z)}
            if last then mesh:strip(line, last, color) end
            last = line
        end
    end
end

function Caps.flat(mesh, far, cloth, shade, seam)
    local function slope(x, y, z)
        local bill = min(1, max(0, (y-41)/13))
        return {x, y - z*(0.085-0.18*bill), z + bill*(0.42*(y-54)-15)}
    end
    local panels = {
        {30, 68, 87}, {30, 90, 116, shade}, {41, 90, 116, shade}, {47, 98, 129, cloth},
        {54, 104, 139, cloth}, {60, 106, 141, seam}, {81, 102, 132, cloth}, {105, 92, 113, cloth},
        {126, 76, 91, cloth}, {139, 51, 61, cloth}, {144, 22, 27, cloth}, {145, 0, 0, cloth},
    }
    panels = loft(mesh, panels, far, slope)
    bill(mesh, far, {width = 79, reach = 45, rise = -6, drop = 2}, shade, seam, leather)
    if far then return end
    stripe(mesh, panels, slope, 1.4, seam)
    mesh:oval(0, 47, -154, 5, 4, 3, leather)
end

function Caps.cycling(mesh, far, cloth, shade, seam, contrast)
    local function dome(x, y, z) return {x, y - z*0.11, z} end
    local panels = {
        {30, 68, 87}, {30, 90, 116, shade}, {34, 91, 117, seam}, {58, 89, 114, cloth},
        {83, 84, 109, cloth}, {105, 75, 96, cloth}, {121, 57, 78, cloth}, {129, 38, 51, cloth},
        {133, 16, 21, cloth}, {134, 0, 0, cloth},
    }
    panels = loft(mesh, panels, far, dome)
    stripe(mesh, panels, dome, 10, contrast)
    bill(mesh, far, {width = 72, reach = 26, rise = 29, drop = 21}, cloth, contrast, leather)
end

return Caps
