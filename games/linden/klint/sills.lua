local M = require("games.linden.scenery.materials")

-- Flowers of the window boxes, one plan per neighbourhood. Petunias read two petal tones, the back of the trumpet, the
-- throat and the eye. Geraniums read the light edge, the inner tone and the back.
local magenta = {0xe2508a, 0xd33d78, 0xa93263, 0x6d1f45, 0xe9c566}
local marigold = {0xf7b83a, 0xeda92e, 0xc98a2b, 0x96581c, 0xd8cf62}
local shell = {0xf6ead6, 0xfdf4e6, 0xdccdb2, 0xb7a463, 0xe5bc48}
local coral = {0xd9603f, 0xcb5036, 0xa8422f, 0x6e2720, 0xe6bd5c}
local brick = {0xc8553b, 0xb1452f, 0xa03f2e}
local cream = {0xfdf0d2, 0xf0dcb0, 0xdfcba4}
local salmon = {{0xe2957c, 0xd9866e, 0xb76d5a, 0x7b3a34, 0xe6c56e}, {0xd87763, 0xc76855, 0xab5a4b, 0x74342f, 0xe6c56e}}
local straw = {{0xecd7ab, 0xe2c995, 0xc6b284, 0x9c8344, 0xdab04a}, {0xf4e7cc, 0xecdcbb, 0xd2c19c, 0xa99558, 0xdab04a}}

local lilac = {0xb79ae0, 0xa688d2, 0x8d72b8, 0x4f3680, 0xe4cf7c}
local amber = {0xec9a50, 0xe08840, 0xbf7036, 0x86431f, 0xe6cf62}
local rose = {0xee706a, 0xe25d5b, 0xba4c4e, 0x7b2a34, 0xe6c56e}

local lush = {leaves = M.palette(M.leaves, {0x2c5233, 0x3d6b38, 0x4f7a3d, 0x6a9449, 0x86a857}),
              greens = {0x4a7a3c, 0x5c8c46, 0x719e52}}
local olive = {leaves = M.palette(M.leaves, {0x3c5628, 0x4c6b30, 0x5a7c37, 0x759447, 0x90a95b}),
               greens = {0x5a7c37, 0x6b8c42, 0x7e9c50}}
local dusty = {leaves = M.palette(M.leaves, {0x344c39, 0x445431, 0x617343, 0x788a54, 0x8f9d68}),
               greens = {0x55683c, 0x66794a, 0x7a8b58}}

local function plan(green, kind, size, reach, heads, sprays, trails, ...)
    return {leaves = green.leaves, greens = green.greens, kind = kind, size = size, reach = reach,
            heads = heads, sprays = sprays, trails = trails, colors = {...}}
end

return {
    mexico = {
        pink = plan(lush, "petunia", 0.092, 0.24, 9, 9, 5, magenta, shell),
        maize = plan(lush, "petunia", 0.092, 0.24, 9, 9, 5, marigold, coral),
        ivory = plan(lush, "petunia", 0.092, 0.24, 9, 9, 5, shell, magenta),
        clay = plan(lush, "petunia", 0.092, 0.24, 9, 9, 5, coral, marigold),
    },
    casa = plan(lush, "petunia", 0.115, 0.31, 5, 5, 0, magenta, marigold, magenta, coral),
    moscow = {
        clay = plan(olive, "geranium", 0.082, 0.24, 3, 5, 2, brick, brick, cream),
        cream = plan(olive, "geranium", 0.082, 0.24, 3, 5, 2, cream, cream, brick),
    },
    -- Long leaves trail over the outer lip.
    ireland = {
        coral = plan(lush, "petunia", 0.088, 0.24, 6, 4, 13, rose, shell),
        lilac = plan(lush, "petunia", 0.088, 0.24, 6, 4, 13, lilac, shell),
        amber = plan(lush, "petunia", 0.088, 0.24, 6, 4, 13, amber, shell),
    },
    oldtown = {
        plan(dusty, "petunia", 0.084, 0.22, 4, 5, 2, unpack(salmon)),
        plan(dusty, "geranium", 0.080, 0.22, 2, 6, 4, unpack(straw)),
        plan(dusty, "petunia", 0.084, 0.22, 4, 5, 2, unpack(straw)),
        plan(dusty, "geranium", 0.080, 0.22, 2, 6, 4, unpack(salmon)),
    },
}
