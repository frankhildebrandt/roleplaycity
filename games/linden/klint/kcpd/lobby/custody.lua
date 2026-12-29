local F = require("games.linden.klint.kcpd.lobby.fittings")

local function camera(b, x, z)
    b:post(x, 4.09, z, 0.39, 0.16, 0xd7d3c7, nil, 12)
    b:post(x, 4.03, z, 0.32, 0.06, F.steel, nil, 12)
    b:post(x, 3.94, z, 0.19, 0.09, 0x15223343, 0.31, 12)
    b:post(x, 3.91, z, 0.06, 0.03, 0x15223343, 0.19, 12)
end

local function holding(b)
    F.partition(b, 0, 40, -18, 18, 11, 2.06, "steel", "HOLDING")
    b:sign("BOOKING", 11, 2.93, 40.14, 0.185, 0, 0xffe6b7)
    for _, x in ipairs({-16, 0, 16}) do camera(b, x, 40.66) end
    for _, x in ipairs({-14, -5, 4, 13}) do F.lamp(b, x, 42) end
    for i = 1, 7 do
        local x = (i - 4) * 5
        local west = i == 1 and -18 or x - 2.5
        local east = i == 7 and 18 or x + 2.5
        F.partition(b, 0, 44, west, east, x, 1.52, "bars", "C 0" .. i)
        if i > 1 then F.wall(b, west, 47, 0.2, 6) end
        b:prop("polizei_pritsche", x - 1.86, 47, 90)
        b:prop("polizei_kopfkissen", x - 1.86, 47.69, 90, 0.47)
        b:prop("polizei_wolldecke", x - 1.86, 46.33, 90, 0.47)
        b:prop("polizei_sanitaermodul", x + 1.58, 49.12, 180)
        b:prop("polizei_sichtschutz", x + 1.78, 47.5, 180)
        b:prop("polizei_zellenlicht", x, 46.98, 0, 4.11)
        b:light(x, 3.95, 46.98, 4.6, 0xd7e9ef, 0.91)
        for j = -6, 6 do b:box(x + j * 0.35, 3.28, 49.67, 0.04, 1.94, 0.06, F.steel) end
    end
    b:wall(0, 1.16, 49.71, 35.8, 2.32, 0.16, F.chalk)
    for _, side in ipairs({-1, 1}) do b:wall(side * 17.74, 2.12, 46.92, 0.16, 4.24, 5.8, F.chalk) end
end

-- A straight, unobstructed route joins the fenced van bay to the interview corridor.
local function booking(b)
    F.partition(b, -1, 4, 20, 40, 30, 2.14, "steel", "BOOKING")
    b:sign("INTERVIEWS", 4.14, 2.93, 30, 0.185, 90, 0xffe6b7)
    b:door(18, 30, 2.4, 90, "steel")
    camera(b, 5.2, 27.1)
    camera(b, 17.1, 32.5)
    b:prop("kcpd_clock", 4.12, 24.7, 90, 1.87)
    for i = 0, 12 do b:prop("polizei_schliessfach", 5.35 + i * 0.59, 20.48, 0) end
    for _, x in ipairs({8, 10.04, 12.08}) do
        b:prop("kcpd_counter", x, 26, 0)
        b:prop("polizei_drehstuhl", x, 24.7, 0)
        b:prop("kcpd_laptop", x, 25.92, 180, 1.04)
        b:prop("kcpd_report", x - 0.61, 26.11, 8, 1.04)
        b:prop("kcpd_radio", x + 0.55, 25.93, 177, 1.04)
    end
    b:prop("kcpd_notices", 15.61, 20.12, 0, 1.36)
    for _, z in ipairs({33.78, 36.18, 38.58}) do b:prop("polizei_wartebank", 4.69, z, 90) end
    for _, z in ipairs({24.73, 33.65}) do
        for _, x in ipairs({7.5, 14.5}) do F.lamp(b, x, z) end
    end
    b:box(14.86, 1.21, 39.83, 3.43, 2.42, 0.12, 0xcac6b8)
    for j = 0, 14 do
        local y = 0.7 + j * 0.1
        b:box(14.86, y, 39.76, 2.62, 0.018, 0.015, F.steel)
        if j % 3 == 0 then b:sign(tostring(70 + 10 * j), 16.32, y, 39.74, 0.114, 180, 0x415159) end
    end
    b:post(14.86, 0, 35.84, 0.43, 0.08, F.steel)
    b:post(14.86, 0.08, 35.84, 0.065, 1.43, F.steel)
    b:wall(14.86, 1.61, 35.84, 0.45, 0.27, 0.39, F.navy)
    b:box(14.86, 1.62, 36.09, 0.16, 0.16, 0.13, 0x142125)
    b:box(14.86, 1.62, 36.16, 0.13, 0.13, 0.017, 0x15354758)
end

return function(b)
    booking(b)
    holding(b)
end
