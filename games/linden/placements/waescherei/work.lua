-- The canvas load travels with the chassis through the existing furniture system.
local function trolley(put, x, z, yaw)
    put("waescherei_wagen", x, z, yaw)
    put("waescherei_ladung", x, z, yaw, .239)
end

local function rack(put, x, z, yaw, dx, dz)
    put("waescherei_stange", x, z, yaw)
    for i = -1, 1 do
        local u, v = x + dx*i, z + dz*i
        local shirt = i == 0 and "waescherei_hemd_rot" or "waescherei_hemd_blau"
        put(shirt, u, v, yaw + 7*i, .99)
        put(i == 0 and "friseur_tuecher" or "motel_waeschestapel", u, v, yaw, .2835)
    end
end

local function wash(put)
    put("waescherei_beladung", 4.28, -5.69)
    for _, x in ipairs({5.48, 6.68}) do
        put("waescherei_waschmaschine", x, -5.69)
    end
    put("waescherei_sortierung", 5.48, -6.272, 0, 1.923)
    put("restaurant_spuele", 6.935, -2.29, -90)
    put("restaurant_arbeitstisch", 6.935, -3.49, -90)
    put("polizei_wandregal", 7.396, -3.77, -90, 1.64)
    for i = -2, 2 do
        local id = i % 2 == 0 and "waescherei_feinwaschmittel" or "waescherei_buntwaschmittel"
        put(id, 7.242, -3.77 + i*.27, -90, 1.722)
    end
    put("waescherei_buntwaschmittel", 6.96, -3.83, -67, .92)
    put("motel_waeschestapel", 6.771, -3.25, -96, .92)
    put("waescherei_waschpulver", 6.67, -3.809, -81, .92)
    put("waescherei_pulverspur", 6.607, -3.64, -66, .92)
    put("waescherei_fleckbuerste", 6.876, -3.579, -17, .92)
    put("waescherei_kantenblech", 6.495, -3.707, -90, .877)
    trolley(put, 3.78, -1.15, 13)
end

local function dry(put)
    for _, x in ipairs({.65, 1.85, 3.05}) do
        put("waescherei_trockner", x, -10.73)
    end
    trolley(put, 1.87, -8.13, 11)
    rack(put, 5.57, -10.87, 0, .68, 0)
    put("waescherei_buegeltisch", 5.52, -8.4)
    put("waescherei_buegeleisen", 5.68, -8.37, -8, .92)
    put("waescherei_paket", 4.81, -8.47, 7, .92)
    put("waescherei_buegeltuch", 5.273, -7.93, 0, .92)
    put("waescherei_kleiderbuegel", 5.736, -8.096, -9, .92)
    put("motel_waeschestapel", 6.25, -8.27, -6, .92)
    for i = -1, 1 do
        put("motel_waeschestapel", 5.52 + .535*i, -8.36, 0, .272)
    end
end

return function(put)
    rack(put, -7.023, -4.92, 90, 0, -.68)
    wash(put)
    dry(put)
end
