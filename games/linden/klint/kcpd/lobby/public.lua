local Acoustics = require("games.linden.klint.kcpd.lobby.acoustics")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local interviews = require("games.linden.klint.kcpd.lobby.interviews")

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

-- A short gallery lets visitors enter either room without crossing another interview.
local function statements(b)
    for _, z in ipairs({12, 20}) do F.wall(b, 11, z, 14, 0.2) end
    for _, x in ipairs({4, 11}) do F.wall(b, x, 17.2, 0.2, 5.6) end
    for i, x in ipairs({4, 11}) do
        local door = F.partition(b, 0, 14.4, x, x + 7, x + 2.1, 1.6, "privacy", "STATEMENT 0" .. i)
        Acoustics.room(b, x, x + 7, 14.4, 20, door)
        F.lamp(b, x + 3.5, 13.2)
        F.lamp(b, x + 3.9, 17.28)
        F.table(b, x + 3.9, 17.28, false)
        b:prop("kcpd_laptop", x + 3.62, 16.97, -90, 0.764)
        b:prop("polizei_stuhl", x + 1.38, 19.27, 180)
        b:prop("kcpd_clock", x + 5.86, 14.52, 0, 1.92)
        b:prop(i == 1 and "kcpd_map" or "kcpd_notices", x + 3.86, 19.88, 180, 1.27)
        F.plant(b, x + 6.29, 19.21)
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
