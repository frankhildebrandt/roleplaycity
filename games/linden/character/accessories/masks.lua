local Eyewear = require("games.linden.character.accessories.eyewear")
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

-- Lower the upper seam under the lenses. The second profile sits lower on the shorter rig.
local function rim(look)
    if (look.eyewear or 1) > 1 then return Eyewear.rim(look) end
    if (look.glasses or 1) == 1 then return 0 end
    local drop = look.body == 2 and look.profile == 2 and 5 or 0
    return (look.glasses == 3 and 18 or 31) + drop
end

-- The cheeks move mostly sideways. The nose and chin need separate room towards the front.
local function fit(look)
    local female = look.body == 2
    local round = math.max(0, 5 - (look.shape or 5)) / 4
    local cheeks = math.max(0, (look.cheeks or 5) - 5) / 4
    local bones = math.max(0, (look.bones or 4) - 4) / 3
    local jaw = math.max(0, (look.jaw or 4) - 4) / 3
    local deep = look.profile == 3
    local wide = look.profile == 2 and not female
    local width = 6 * round + 3 * cheeks + 2 * bones + jaw + (wide and 3 or 0)
    local side = 4 * cheeks + 3 * bones + (wide and 7 or 0) + (female and 4 or 0) + (deep and 3 or 0)
    local nose = 1.7 * ((look.depth or 4) - 4)
    local bridge = (look.bridge or 4) - 4
    if (look.glasses or 1) > 1 or (look.eyewear or 1) > 1 then
        bridge = bridge + math.max(0, 4 - (look.noseLength or 4)) + 0.5 * math.max(0, (look.nose or 5) - 5)
    end
    local tip = math.max(0, 4 - (look.tip or 4))
    local chin = 1.5 * ((look.chin or 5) - 5) + (deep and 9 or 0)
    local lips = 0.65 * math.max(0, (look.lips or 5) - 5)
    local drop = 2.7 * ((look.chinHeight or 4) - 4) + (look.age or 1) - 1
    return {width = width, side = side, nose = nose, bridge = bridge, tip = tip, chin = chin, lips = lips, drop = drop,
            female = female, rim = rim(look)}
end

local function section(row, shape, bandana)
    local center, side, w = unpack(row)
    local points = {}
    local lower = math.min(1, math.max(0, (center-60)/43))
    local bridge = math.max(0, (40-center)/27)
    local nose = math.min(1, math.max(0, (82-center)/30))
    local front = shape.nose * nose + shape.bridge * bridge + shape.tip * (1-bridge) * nose + shape.chin * lower
    front = front + shape.lips * math.max(0, 1-abs(center-87)/25)
    for i = -6, 6 do
        local t = abs(i) / 6
        local x = (w + shape.width) * i / 6
        local y = center + (side-center)*t^(center > 100 and 3 or 2)
        y = y + shape.drop * math.max(0, (center-90)/46) * (1-t*t)
        local d = row[abs(i)+4] + front * (1-t*t) + shape.side * t*t
        if shape.rim > 0 and center < 61 then
            local edge = shape.rim - math.max(0, shape.rim-20) * math.max(0, 1-abs(x)/27)
            local shift = math.max(0, edge-13-17*t*t) * (61-center)/48
            y, d = y + shift, d + shift * math.max(0, (42-center)/75)
        end
        if bandana then
            local tail = math.max(0, (center-80)/56) * (1-t)
            y, d = y + 24*tail, d + 19*tail
        end
        points[i+7] = {x, -y*(shape.female and 0.91 or 1), -d + (shape.female and 14 or 0)}
    end
    return points
end

local function bind(mesh, points, radius, color)
    for i = 2, #points do mesh:tube(points[i-1], points[i], radius, color, nil, 5) end
end

local function straps(mesh, top, bottom, shape, color)
    local shift = shape.female and 8 or 0
    local x = 79 + shape.width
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
local function wrap(mesh, rows, width, fabric, edge)
    local last
    for i, row in ipairs(rows) do
        local t = (i-1) / (#rows-1)
        local y, x = -54 - 36*t, 77 + width - 6*t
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

local mask = Mesh.cached(function(mesh, look, far)
    local shape, style = fit(look), look.mask
    local fabric, edge, trim = unpack(colors[style])
    local rows, seam = {}, {}
    for i, row in ipairs(profile) do
        local points = section(row, shape, style == 4)
        rows[i], seam[i] = points, points[7]
        if i > 1 then
            if style == 3 and not far and i >= 3 and i <= 5 then
                pleat(mesh, rows[i-1], points, fabric, trim)
            else
                mesh:strip(points, rows[i-1], i == #profile and edge or fabric)
            end
        end
    end
    if style == 4 then wrap(mesh, rows, shape.width, fabric, edge) end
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
        straps(mesh, rows[1], rows[#rows], shape, edge)
    end
end)

return function(renderer, pose, look, far)
    local female = look.body == 2
    local key = string.char(look.body, look.mask, far and 1 or 0, look.profile or 1, look.shape or 5,
                            look.cheeks or 5, look.bones or 4, look.jaw or 4, look.depth or 4,
                            look.bridge or 4, look.tip or 4, look.chin or 5, look.chinHeight or 4,
                            look.age or 1, look.lips or 5, look.glasses or 1, look.eyewear or 1, look.nose or 5, look.noseLength or 4)
    local model = mask(look, key, far)
    renderer:attach(model, pose, "head", 0, female and 1.588 or 1.7, 0, 0, 0, 0)
end
