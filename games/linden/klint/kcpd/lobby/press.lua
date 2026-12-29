local F = require("games.linden.klint.kcpd.lobby.fittings")
local M = require("games.linden.scenery.materials")
local center = 5.25
local bronze, ink = M.lacquer + 0xc2a66b, M.lacquer + 0x182b39

-- A gold shield with the same five-point star as the entrance faces the cameras.
local function crest(b)
    local x, y = -17.495, 2.64
    for i = -18, 18 do
        local u = math.abs(i / 18)
        local top, base = 0.79 - 0.14 * u, -0.91 + 0.61 * u^1.55
        local mid, h = y + (top + base) / 2, top - base
        local z = center + i * 0.04
        b:box(x, mid, z, 0.074, h, 0.04, bronze)
        if math.abs(i) < 17 then b:box(x + 0.044, mid, z, 0.02, h - 0.14, 0.04, ink) end
    end
    -- Fill the convex centre and five rays in narrow horizontal courses.
    for i = -19, 23 do
        local v = i / 24
        local h = 0.022
        local w = v > 0.3 and (1 - v) * 0.32 or v > -0.14 and 0.41 + 1.21 * (v + 0.14) or 0
        if w > 0 then
            b:box(x + 0.064, y + v * 0.5, center, 0.02, h, w, bronze)
        else
            local outer = 0.41 - (v + 0.14) * 0.29
            local inner = math.max(0, -(v + 0.41) * 1.45)
            for s = -1, 1, 2 do
                b:box(x + 0.064, y + v * 0.5, center + s * (inner + outer) / 4, 0.02, h, (outer - inner) / 2, bronze)
            end
        end
    end
end

-- Keep the oak stage flush with the aisle so the speaker can reach the lectern on both sides.
local function stage(b)
    b:wall(-17.65, 2.125, center, 0.24, 4.25, 6.84, F.navy)
    b:box(-16.13, 0.006, center, 2.8, 0.012, 6.56, F.oak)
    b:box(-14.76, 0.013, center, 0.055, 0.012, 6.56, bronze)
    b:box(-16.09, 4.08, center, 2.88, 0.28, 6.8, F.navy)
    b:box(-14.64, 4.01, center, 0.034, 0.047, 6.8, bronze)
    for side = -1, 1, 2 do
        for j = 0, 7 do
            b:box(-17.465, 2.02, center + side * (2.43 + j * 0.12), 0.13, 4.04, 0.07, F.oak)
        end
        b:box(-17.487, 2.02, center + side * 2.31, 0.09, 4.04, 0.034, F.light)
        b:box(-17.487, 2.49, center + side * 1.5, 0.09, 0.032, 1.13, bronze)
        b:prop("ton_softbox", -14.13, center + side * 2.68, 90 - side * 56)
        b:light(-14.44, 1.9, center + side * 2.21, 4.5, 0xfff8ec, 0.73)
    end
    for j = -2, 2 do
        b:post(-15.27, 3.91, center + j, 0.22, 0.04, F.light, nil, 12)
    end
    crest(b)
    b:sign("KLINT CITY POLICE DEPARTMENT", -17.495, 3.68, center, 0.183, 90, 0xffe6c6)
end

local function lectern(b)
    local x = -15.58
    b:wall(x, 0.56, center, 0.59, 1.1, 1.03, F.oak)
    b:box(x, 0.089, center, 0.74, 0.154, 1.21, F.navy)
    b:box(x, 1.076, center, 0.72, 0.055, 1.19, bronze)
    b:box(x, 1.14, center, 0.78, 0.084, 1.26, F.oak)
    b:box(x + 0.303, 0.69, center, 0.035, 0.53, 0.91, bronze)
    b:box(x + 0.325, 0.69, center, 0.019, 0.49, 0.87, ink)
    b:sign("KCPD", x + 0.34, 0.69, center, 0.196, 90, 0xffddb1)
    b:prop("kcpd_report", x - 0.09, center, -90, 1.183)
    for side = -1, 1, 2 do
        local z = center + side * 0.31
        b:post(x + 0.17, 1.18, z, 0.13, 0.034, F.steel)
        b:post(x + 0.17, 1.21, z, 0.022, 0.243, ink)
        b:box(x + 0.079, 1.45, z, 0.213, 0.023, 0.023, ink)
        b:box(x - 0.064, 1.45, z, 0.115, 0.06, 0.06, 0x202323)
        b:box(x - 0.017, 1.45, z, 0.014, 0.063, 0.063, 0x01e44734)
    end
end

return function(b)
    F.partition(b, 1, -6.8, 1.75, 8.76, center, 1.9, "steel", "PRESS ROOM")
    F.wall(b, -12.4, 8.76, 11.2, 0.2)
    stage(b)
    lectern(b)
    for side = -1, 1, 2 do
        b:prop("ton_kamera", -8.45, center + side * 2.07, 90 - side * 16)
        for _, x in ipairs({-13.1, -11.72, -10.34}) do
            for _, offset in ipairs({1.11, 2.15}) do
                b:prop("polizei_stuhl", x, center + side * offset, -90)
            end
        end
        F.lamp(b, -11.56, center + side * 1.66)
    end
    b:light(-16.23, 3.6, center, 4.7, 0xffe7c7, 0.87)
end
