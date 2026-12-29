local Fit = require("games.linden.character.accessories.fit")
local Armwear = require("games.linden.character.armwear")
local Mesh = require("games.linden.character.accessories.mesh")
local bands = require("games.linden.character.accessories.wrist_bands")
local lotfaden = require("games.linden.character.accessories.lotfaden.wrists")
local salzgold = require("games.linden.character.accessories.salzgold.wrists")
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
        [0] = {27, 27, 30, 33, 35, 35, 31, 29, 28, 31, 32, 32, 33, 34, 31, 30},
        {31, 30, 32, 37, 40, 38, 35, 34, 34, 38, 44, 47, 41, 38, 37, 43},
        {56, 60, 62, 59, 51, 49, 48, 45, 45, 54, 69, 66, 71, 67, 62, 67},
        {44, 46, 46, 44, 43, 44, 44, 43, 44, 46, 49, 54, 48, 47, 47, 44},
        {24, 24, 26, 29, 31, 32, 28, 26, 25, 28, 29, 29, 30, 28, 29, 27},
        {37, 38, 42, 44, 44, 43, 39, 37, 37, 37, 38, 39, 39, 41, 41, 39},
        {48, 53, 59, 56, 53, 48, 41, 34, 33, 33, 36, 41, 47, 50, 51, 49},
        left = {
            [1] = {34, 32, 31, 35, 37, 38, 36, 34, 33, 33, 33, 37, 41, 43, 43, 37},
            [3] = {47, 48, 50, 54, 56, 57, 54, 50, 47, 48, 50, 55, 48, 45, 44, 46},
            [6] = {48, 54, 58, 52, 47, 42, 39, 38, 40, 43, 47, 48, 48, 51, 51, 48},
        },
    },
    {
        [0] = {24, 24, 26, 28, 31, 30, 28, 26, 26, 28, 30, 31, 31, 31, 30, 27},
        {29, 28, 28, 33, 32, 35, 33, 31, 34, 37, 41, 44, 44, 49, 46, 43},
        {54, 56, 55, 51, 46, 45, 45, 42, 44, 52, 66, 65, 65, 64, 59, 64},
        {42, 40, 42, 37, 35, 38, 40, 39, 40, 41, 45, 52, 44, 44, 44, 44},
        {21, 21, 23, 25, 26, 25, 23, 21, 21, 23, 26, 26, 27, 26, 26, 24},
        {36, 35, 36, 37, 37, 38, 36, 34, 35, 35, 37, 38, 37, 39, 40, 39},
        {47, 49, 54, 49, 46, 43, 36, 31, 30, 31, 35, 42, 45, 48, 49, 50},
        left = {
            [1] = {30, 27, 27, 29, 32, 35, 38, 33, 31, 30, 32, 34, 39, 43, 45, 34},
            [3] = {45, 44, 46, 47, 48, 50, 49, 45, 43, 42, 46, 52, 46, 42, 41, 46},
            [6] = {46, 51, 53, 46, 41, 37, 34, 33, 37, 41, 46, 47, 50, 50, 49, 46},
        },
    },
}

-- Millimetres at each of the same sixteen angles for a full body morph.
-- Exposed wrists and glove cuffs follow the skin. A long sleeve follows the cloth instead.
local offsets = {
    {
        wrist = {
            broad = {1, 2, 2, 2, 1, 0, 0, 1, 2, 2, 3, 2, 1, 2, 1, 0},
            soft = {0, 0, 0, 0, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0},
            toned = {-1, -1, 1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, -2},
        },
        sleeve = {
            slim = {0, 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, -1, 0, 0, 0, 0},
            broad = {1, 2, 3, 3, 2, 1, -1, -1, 0, 2, 4, 4, 3, 3, 3, 1},
            soft = {-2, -2, -1, -1, 0, 0, 0, 0, 0, 1, 1, 1, 0, -1, 0, -1},
            toned = {-4, -4, -2, -1, 0, 1, 1, 1, 1, 1, 0, -1, -2, -3, -3, -3},
        },
    },
    {
        wrist = {
            slim = {-1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, -2, -1, -1, 0, -1},
        },
        sleeve = {
            slim = {-1, -1, 0, 0, 2, 2, 1, 0, -1, -1, -2, -3, -1, 0, 1, 0},
            broad = {0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0, 0},
            toned = {0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0},
        },
    },
}

local function contour(look, sleeve, sign)
    local body = sizes[look.body]
    local base = sign < 0 and body.left[sleeve] or body[sleeve]
    local shape = offsets[look.body]
    local delta = (sleeve == 4 or sleeve == 0) and shape.wrist or shape.sleeve
    return Fit.section(look, base, delta)
end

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
local bracelet = Mesh.cached(function(mesh, look, sleeve, style, sign, padding)
    local size = contour(look, sleeve, sign)
    local r = size[9] + padding
    local function fit(x, y, z, angle)
        local pos = (sign * angle * 8 / pi) % 16
        local i = math.floor(pos)
        local a, b = size[i + 1], size[(i + 1) % 16 + 1]
        local offset = a + (b - a) * (pos - i) - size[9]
        return {x + offset * sin(angle), y, z - offset * cos(angle)}
    end
    local band = bands[style] or lotfaden[style] or salzgold[style]
    if band then
        band(mesh, r, fit, function(a, y, offset)
            return fit((r+offset)*sin(a), y, -(r+offset)*cos(a), a)
        end)
        if not bands[style] and mesh.geometry.smooth then mesh.geometry:smooth(32) end
    elseif style == 2 then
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

-- Separate jackets stop above the mount. Fit new bands to the exposed shirt cuff or bare wrist.
local cuffs = {[1] = 1, [5] = 5, [6] = 6}
local function wrist(renderer, pose, look, sleeve, sign, style)
    if salzgold[style] and Armwear.boxing(look, sign) then return end
    local x, y, z, yaw, pitch, roll = unpack(mounts[look.body])
    if style >= 5 and (sleeve == 2 or sleeve == 3) then
        local shirt = look.top == 1 and look.dress == 1 and look.costume == 1 and look.swim == 1
        sleeve = shirt and cuffs[look.outfit] or 4
    end
    local padding = sleeve == 4 and salzgold[style] and salzgold.allowance(look, sign) or 0
    if sleeve == 4 and (padding > 0 or Armwear.covered(look, sign)) then sleeve = 0 end
    local left = sign < 0
    local key = Fit.key(look, left and 1 or 0, sleeve, style, padding)
    local joint = left and "lowerarm_l" or "lowerarm_r"
    local model = bracelet(look, key, sleeve, style, sign, padding)
    renderer:attach(model, pose, joint, sign*x, y, z, sign*yaw, pitch, sign*roll)
end

return function(renderer, pose, look, sleeve)
    if sleeve == 7 then sleeve = 4 end
    if (look.wristL or 1) > 1 then wrist(renderer, pose, look, sleeve, -1, look.wristL) end
    if (look.wristR or 1) > 1 then wrist(renderer, pose, look, sleeve, 1, look.wristR) end
end
