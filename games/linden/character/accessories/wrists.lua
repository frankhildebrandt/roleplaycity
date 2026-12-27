local Mesh = require("games.linden.character.accessories.mesh")
local sin, cos, pi = math.sin, math.cos, math.pi

-- Sixteen millimetres up the forearm, with local Z pointing out of the back of the hand.
local mounts = {
    {0.4903, 1.1372, -0.1997, 1.490, -0.748, 0.853},
    {0.4352, 1.0559, -0.1580, 1.582, -0.747, 0.686},
}

-- Radial clearance sampled every 22.5 degrees across the cuff, starting on the palm side.
-- Each jacket uses its own section. The shirt and suit sleeves differ between arms.
-- Section zero fits the turned glove cuff under short sleeves.
local sizes = {
    {
        [0] = {30, 29, 31, 33, 35, 35, 33, 30, 29, 31, 32, 33, 32, 32, 31, 30},
        {32, 31, 33, 36, 40, 38, 35, 35, 35, 39, 44, 44, 41, 38, 37, 39},
        {57, 59, 59, 58, 53, 49, 48, 46, 48, 57, 68, 67, 69, 66, 63, 65},
        {45, 46, 47, 44, 43, 44, 44, 43, 45, 47, 49, 50, 49, 48, 48, 46},
        {25, 26, 28, 29, 30, 30, 28, 27, 25, 25, 26, 28, 29, 29, 28, 26},
        {38, 39, 41, 44, 44, 43, 40, 37, 37, 38, 39, 40, 40, 41, 41, 39},
        {48, 51, 58, 57, 52, 48, 41, 34, 33, 33, 34, 41, 45, 49, 51, 50},
        left = {
            [1] = {35, 33, 32, 35, 38, 38, 36, 35, 34, 33, 34, 37, 41, 43, 43, 38},
            [3] = {48, 50, 51, 54, 56, 57, 54, 50, 48, 48, 50, 53, 47, 45, 45, 46},
            [6] = {48, 53, 56, 52, 46, 43, 40, 38, 40, 43, 48, 47, 49, 52, 51, 47},
        },
    },
    {
        [0] = {26, 25, 26, 29, 31, 31, 29, 27, 27, 29, 31, 31, 32, 32, 30, 28},
        {32, 29, 28, 32, 33, 34, 33, 33, 35, 38, 40, 44, 45, 48, 47, 44},
        {55, 56, 53, 51, 48, 46, 45, 44, 47, 55, 67, 64, 65, 63, 60, 65},
        {43, 41, 43, 39, 37, 38, 39, 40, 41, 43, 45, 51, 46, 45, 45, 44},
        {22, 23, 24, 25, 25, 25, 24, 23, 21, 21, 23, 25, 26, 26, 24, 23},
        {35, 35, 36, 37, 37, 38, 37, 35, 36, 37, 38, 40, 39, 38, 38, 37},
        {46, 47, 54, 50, 46, 43, 38, 31, 31, 31, 36, 41, 45, 49, 48, 48},
        left = {
            [1] = {31, 28, 28, 29, 32, 35, 36, 34, 32, 31, 32, 34, 38, 43, 41, 35},
            [3] = {45, 45, 47, 47, 49, 51, 50, 47, 44, 44, 47, 48, 43, 43, 42, 44},
            [6] = {45, 49, 51, 47, 41, 39, 36, 35, 37, 40, 47, 46, 48, 49, 48, 45},
        },
    },
}

local function watch(mesh, depth)
    local metal, light, face = 0x8798a0, 0xe9f2ee, 0x102e3d
    local z = depth + 2
    mesh:box(0, 0, z-4, 43, 24, 8, metal)
    mesh:tube({0, 0, z-3}, {0, 0, z+3}, 20.5, metal, 20.5, 28)
    mesh:tube({0, 0, z+3}, {0, 0, z+5}, 20.5, light, 19, 28)
    mesh:tube({0, 0, z+5}, {0, 0, z+5.6}, 17.6, face, 17.6, 28)
    mesh:tube({0, 20, z}, {0, 23, z}, 3.3, light, 3.3, 10)
    for i = 1, 12 do
        local angle = i * pi / 6
        mesh:box(14.5*cos(angle), 14.5*sin(angle), z+6, i % 3 == 0 and 4 or 2, 1.2, 0.6, light, angle)
    end
    mesh:box(-3.5, 2, z+6.6, 10, 2.2, 0.7, light, -0.52)
    mesh:box(5, 3, z+7, 14, 1.5, 0.7, light, 0.54)
    mesh:box(0, -5, z+7.5, 0.9, 17, 0.6, 0xff6d3b)
    mesh:oval(0, 0, z+8, 1.8, 1.8, 1, 0xffc674, 8)
end

-- The left mount mirrors the rotation. Reverse the sampled contour as well.
local bracelet = Mesh.cached(function(mesh, size, style, sign)
    local r = size[9]
    local function fit(x, y, z, angle)
        local pos = (sign * angle * 8 / pi) % 16
        local i = math.floor(pos)
        local a, b = size[i + 1], size[(i + 1) % 16 + 1]
        local offset = a + (b - a) * (pos - i) - r
        return {x + offset * sin(angle), y, z - offset * cos(angle)}
    end
    if style == 2 then
        mesh:loft({
            {-11, r-5, r-5}, {-11, r, r, 0x151b21}, {-9, r, r, 0x67696a},
            {9, r, r, 0x262e36}, {11, r, r, 0x67696a}, {11, r-5, r-5, 0x151b21},
            {-11, r-5, r-5, 0x13181c},
        }, 32, fit)
        watch(mesh, r)
    elseif style == 3 then
        for i = -1, 1, 2 do
            local y = i * 6
            mesh:loft({
                {y-5.5, r-5, r-5}, {y-5.5, r-1, r-1, 0x43251c}, {y-4.5, r, r, 0xb07549},
                {y+4.5, r, r, i > 0 and 0x8c492d or 0x623220},
                {y+5.5, r-1, r-1, 0xba8156}, {y+5.5, r-5, r-5, 0x43251c},
                {y-5.5, r-5, r-5, 0x37211a},
            }, 32, fit)
        end
        mesh:box(0, 0, r, 13, 23, 3, 0x49271c)
        for y = -6, 6, 12 do mesh:oval(0, y, r+1, 3, 3, 2, 0xefbd75, 8) end
    else
        local gold, edge = 0xe5a858, 0xffdf96
        mesh:loft({
            {-6, r-5, r-5}, {-6, r-1, r-1, gold}, {-4.5, r, r, edge}, {-2, r, r, gold},
            {2, r, r, 0x20515a}, {4.5, r, r, gold}, {6, r-1, r-1, edge},
            {6, r-5, r-5, gold}, {-6, r-5, r-5, 0xb47535},
        }, 32, fit)
    end
end)

local function wrist(renderer, pose, look, sleeve, sign, style)
    local x, y, z, yaw, pitch, roll = unpack(mounts[look.body])
    local sizesForBody = sizes[look.body]
    local left = sign < 0
    local size = (left and sizesForBody.left[sleeve]) or sizesForBody[sleeve]
    local key = look.body * 1000 + (left and 100 or 0) + sleeve * 10 + style
    local joint = left and "lowerarm_l" or "lowerarm_r"
    renderer:attach(bracelet(key, size, style, sign), pose, joint, sign*x, y, z, sign*yaw, pitch, sign*roll)
end

return function(renderer, pose, look, sleeve)
    if sleeve == 7 then sleeve = 4 end
    if sleeve == 4 and (look.gloves or 1) > 1 then sleeve = 0 end
    if (look.wristL or 1) > 1 then wrist(renderer, pose, look, sleeve, -1, look.wristL) end
    if (look.wristR or 1) > 1 then wrist(renderer, pose, look, sleeve, 1, look.wristR) end
end
