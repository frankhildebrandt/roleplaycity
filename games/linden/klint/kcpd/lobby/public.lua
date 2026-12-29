local F = require("games.linden.klint.kcpd.lobby.fittings")

-- Every visitor can reach the washrooms without using the staff corridor.
local function washroom(b, west, east, entry, name)
    local x = (west + east) / 2
    F.partition(b, 0, 11, west, east, entry, 1.65, "privacy", name)
    F.wall(b, east, 15, 0.2, 8)
    F.wall(b, x, 17.45, 0.16, 3.1)
    for side = -1, 1, 2 do
        local u = x + side * (east - west) / 4
        F.partition(b, 0, 15.9, u - (east - west) / 4, u + (east - west) / 4, u, 1.16, "privacy")
        b:prop("polizei_wc", u, 18.39, 180)
        b:prop("polizei_papierhalter", u + 0.44, 18.88, 180, 0.72)
        b:prop("krankenhaus_haltegriff", u, 18.88, 180, 1.15)
        local z = 13.45 + side * 0.52
        b:prop("polizei_waschbecken", east - 0.38, z, -90)
        b:prop("polizei_spiegel", east - 0.12, z, -90, 1.21)
        b:prop("kneipe_seifenspender", east - 0.28, z + 0.25, -90, 0.91)
        b:prop("polizei_zellenlicht", u, 17.37, 0, 4.11)
    end
    b:prop("autohaus_treteimer", east - 0.43, 12.02, -90)
    b:prop("krankenhaus_spender", east - 0.12, 14.82, -90, 1.22)
    F.lamp(b, x, 14.4)
end

local function statements(b)
    for _, z in ipairs({12, 20}) do F.wall(b, 11, z, 14, 0.2) end
    F.partition(b, -1, 4, 12, 20, 16, 1.82, "steel", "STATEMENTS")
    for _, x in ipairs({8.2, 14.38}) do
        F.table(b, x, 16, false)
        F.lamp(b, x, 16)
    end
    b:wall(11.25, 0.82, 17.37, 0.15, 1.64, 5.06, F.oak)
    b:prop("kcpd_notices", 8.14, 12.12, 0, 1.36)
    b:prop("kcpd_map", 14.38, 12.12, 0, 1.27)
    F.plant(b, 16.97, 19.02)
end

-- High sills admit daylight while screening the tables from the street.
local function interviews(b)
    F.wall(b, -12.5, 19, 11, 0.2)
    local front = 19
    for i, z in ipairs({24, 31, 37}) do
        local back = z + 3
        F.partition(b, 1, -7, front, back, z, 1.7, "privacy", "INTERVIEW 0" .. i)
        if i < 3 then F.wall(b, -12.5, back, 11, 0.2) end
        local mid = (front + back) / 2
        b:box(-17.75, 1.28, mid, 0.1, 2.56, back - front - 0.18, F.chalk)
        b:box(-17.66, 2.55, mid, 0.1, 0.08, back - front - 0.18, F.oak)
        b:box(-13, 1.73, front + 0.15, 3.2, 1.57, 0.085, F.navy)
        b:box(-13, 1.73, front + 0.2, 3.04, 1.39, 0.025, 0x15344851)
        b:prop("kcpd_clock", -9, front + 0.12, 0, 1.88)
        b:prop("polizei_stuhl", -10, back - 0.58, 180)
        F.table(b, -12.9, mid, true)
        F.lamp(b, -12.9, mid)
        front = back
    end
end

return function(b)
    b:wall(-17.76, 1.34, 15, 0.1, 2.68, 8, F.chalk)
    washroom(b, -18, -12, -15, "MEN")
    washroom(b, -12, -7, -9, "WOMEN")
    statements(b)
    interviews(b)
    for _, z in ipairs({21.7, 29.5, 36.3}) do F.lamp(b, -3.86, z) end
end
