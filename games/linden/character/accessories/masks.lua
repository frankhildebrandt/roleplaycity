local Mesh = require("games.linden.character.accessories.mesh")
local abs = math.abs

-- Centre and side drops from the eyes, half-width and depths across half the face.
local profile = {
    {13, 30, 72, 179, 170, 159, 154, 148, 138, 108},
    {26, 34, 72, 188, 182, 170, 161, 152, 140, 108},
    {42, 42, 71, 192, 188, 176, 166, 154, 140, 107},
    {61, 51, 70, 187, 183, 174, 164, 151, 137, 103},
    {82, 61, 69, 182, 179, 172, 162, 149, 135, 101},
    {103, 70, 68, 174, 171, 166, 156, 145, 131, 104},
    {122, 76, 67, 166, 163, 158, 150, 140, 125, 103},
    {136, 81, 65, 138, 137, 135, 132, 127, 118, 101},
}

local colors = {
    [2] = {0x283344, 0x141d2e, 0x3c495e},
    [3] = {0x79c4d9, 0xe7f5ef, 0xc3e6e9},
    [4] = {0x9d303c, 0x651e30, 0xefbf86},
}

local function section(row, female, broad, bandana)
    local center, side, w = unpack(row)
    local points = {}
    local widen = broad and 1.08 or 1
    for i = -6, 6 do
        local t = abs(i) / 6
        local x = w * i / 6
        local y = center + (side-center)*t^(center > 100 and 3 or 2)
        local d = row[abs(i)+4] + (broad and 3 or 0)
        if bandana then
            local tail = math.max(0, (center-80)/56) * (1-t)
            y, d = y + 24*tail, d + 19*tail
        end
        points[i+7] = {x*widen, -y*(female and 0.91 or 1), -d + (female and 14 or 0)}
    end
    return points
end

local function bind(mesh, points, radius, color)
    for i = 2, #points do mesh:tube(points[i-1], points[i], radius, color, nil, 5) end
end

local function straps(mesh, top, bottom, female, broad, color)
    local shift = female and 8 or 0
    local x = broad and 86 or 79
    for sign = -1, 1, 2 do
        local i = 7 + 6*sign
        bind(mesh, {
            top[i], {x*sign, -16, -74+shift}, {x*sign, 4, -57+shift},
            {68*sign, -4, -30+shift}, {68*sign, -42, -39+shift},
            {(x-6)*sign, -52, -59+shift}, bottom[i],
        }, 1.65, color)
    end
end

-- Continue the kerchief below the ears and tie it behind the head.
local function wrap(mesh, rows, broad, fabric, edge)
    local last
    for i, row in ipairs(rows) do
        local t = (i-1) / (#rows-1)
        local y, x = -54 - 36*t, (broad and 86 or 77) - 6*t
        local line = {
            row[#row], {x, y+5, -71}, {x-2, y, -39}, {x-11, y, -8}, {x-31, y+4, 17},
            {0, y+9, 33}, {31-x, y+4, 17}, {11-x, y, -8}, {2-x, y, -39}, {-x, y+5, -71}, row[1],
        }
        if last then mesh:strip(line, last, i == #rows and edge or fabric) end
        last = line
    end
    mesh:oval(0, -63, 34, 17, 15, 13, edge)
    mesh:tube({0, -65, 36}, {27, -96, 43}, 11, fabric, 1)
    mesh:tube({0, -65, 36}, {-19, -108, 40}, 10, fabric, 1)
end

local function pleat(mesh, top, bottom, fabric, trim)
    local ridge = {}
    for i, p in ipairs(bottom) do
        local depth = 1 - abs(i-7)/7
        ridge[i] = {p[1], p[2]+2.5*depth, p[3]-3*depth}
    end
    mesh:strip(ridge, top, fabric)
    mesh:strip(bottom, ridge, trim)
end

local mask = Mesh.cached(function(mesh, style, female, broad, far)
    local fabric, edge, trim = unpack(colors[style])
    local rows, seam = {}, {}
    for i, row in ipairs(profile) do
        local points = section(row, female, broad, style == 4)
        rows[i], seam[i] = points, points[7]
        if i > 1 then
            if style == 3 and not far and i >= 3 and i <= 5 then
                pleat(mesh, rows[i-1], points, fabric, trim)
            else
                mesh:strip(points, rows[i-1], i == #profile and edge or fabric)
            end
        end
    end
    if style == 4 then wrap(mesh, rows, broad, fabric, edge) end
    if far then return end
    bind(mesh, rows[1], 2.1, edge)
    bind(mesh, rows[#rows], 1.8, edge)
    if style == 4 then
        bind(mesh, rows[7], 1.6, trim)
        bind(mesh, rows[6], 1.2, trim)
    else
        if style == 2 then bind(mesh, seam, 1.15, trim) end
        for i = 2, #rows do
            for j = 1, 13, 12 do mesh:tube(rows[i][j], rows[i-1][j], 2, edge) end
        end
        straps(mesh, rows[1], rows[#rows], female, broad, edge)
    end
end)

return function(renderer, pose, look, far)
    local female = look.body == 2
    local broad = (look.shape or 5) <= 3 or (look.cheeks or 5) > 7 or (look.jaw or 4) > 5
    local key = look.body * 100 + (broad and 10 or 0) + (far and 4 or 0) + look.mask
    local model = mask(key, look.mask, female, broad, far)
    renderer:attach(model, pose, "head", 0, female and 1.588 or 1.7, 0, 0, 0, 0)
end
