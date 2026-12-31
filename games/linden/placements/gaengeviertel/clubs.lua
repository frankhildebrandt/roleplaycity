local Homes = require("games.linden.placements.gaengeviertel.homes")
local Clubs = {}

local function bar(put)
    put("kneipe_tresen", -2.569, -2.956, 90)
    put("kneipe_zapfanlage", -2.676, -2.85, 90, 1.056)
    put("kneipe_windlicht", -2.711, -2.24, 0, 1.056)
    put("kneipe_knabberschale", -2.644, -3.523, 0, 1.056)
    for _, z in ipairs({-2.37, -3.49}) do
        put("kneipe_barhocker", -1.636, z, -90)
        put("kneipe_pils", -2.244, z, 90, .810)
    end
    put("kneipe_regal", .651, -3.438, -90)
    for i, id in ipairs({"kneipe_kaigold", "kneipe_sanddorn", "kneipe_roter_priel"}) do
        for j = 0, 3 do
            put(id, .663, -3.098-j*.219, -86+3*j, .98+(i-1)*.48)
        end
    end
end

function Clubs.ropewalk(put)
    bar(put)
    put("kneipe_stammtisch", -5.79, -2.747)
    for side = -1, 1, 2 do
        put("kneipe_polsterbank", -5.79, -2.747+side*1.044, side == 1 and 180 or 0)
        put("kneipe_wasserglas", -5.32, -2.747+side*.317, 0, .779)
        put("kneipe_pils", -6.31, -2.747+side*.317, 0, .779)
    end
    put("kneipe_windlicht", -5.806, -2.774, 0, .779)
    put("kneipe_dartscheibe", -7.903, -4.976, 90, 1.734)
    put("kneipe_rettungsring", -7.922, -.871, 90, 1.63)
    put("kneipe_kuestenbild", -5.931, -5.795, 0, 1.908)
    put("restaurant_rundtisch", -5.865, -7.802)
    put("ganghof_skat", -5.865, -7.802, -8, .772)
    for side = -1, 1, 2 do
        put("restaurant_stuhl", -5.865+side*1.013, -7.802, -90*side)
    end
    put("restaurant_stuhl", -5.91, -6.779, 175)
    put("ganghof_knotenbrett", -7.881, -7.804, 90, 1.135)
    put("polizei_transportkoffer", -2.742, -9.068, 8)
    put("polizei_akten", -3.531, -9.087, -12)
    Homes.wc(put, -1.153, -9.5)
    Homes.basin(put, .95, -7.534)
    put("motel_handtuchhalter", -1.75, -7.54, 90, 1.318)
end

function Clubs.works(put)
    put("ganghof_presse", 3.596, -3.572, -31)
    put("ganghof_walzbank", 4.913, -6.638, -90)
    put("ganghof_werkbank", .637, -8.084)
    put("baudi_haus_lieferschein", .692, -7.791, 8, .958)
    put("polizei_becher", 1.251, -7.952, -19, .958)
    put("kneipe_barhocker", .522, -7.006, -177)
    put("baudi_haus_hubwagen", 3.51, -7.421, -14)
    put("baudi_haus_loescher", 2.525, -.297, 180, .343)
    put("polizei_wanduhr", -1.373, -1.391, 90, 1.77)
    put("ganghof_haspel", -.644, -1.044, 13)
    put("kneipe_polsterbank", -3.529, -.817, 180)
    put("kneipe_stammtisch", -3.529, -1.835)
    put("restaurant_stuhl", -4.154, -2.842, 19)
    put("restaurant_stuhl", -2.978, -2.872, -16)
    put("restaurant_buch", -3.382, -1.776, -20, .779)
    put("restaurant_stift", -3.669, -1.778, -25, .779)
    put("polizei_becher", -4.186, -2.107, 31, .779)
    put("kneipe_windlicht", -2.891, -1.632, 0, .779)
    put("ganghof_seekarte", -5.48, -2.174, 90, 1.165)
    put("polizei_regal", -2.536, -5.421, 0)
    for i = 0, 3 do
        put("polizei_akten", -2.761, -5.413, 0, .19+i*.42)
        put("polizei_ordner", -2.196, -5.413, 0, .19+i*.42)
    end
    Homes.wc(put, -4.749, -8.7)
    put("motel_waschtisch", -2.553, -8.431)
    put("motel_spiegel", -2.553, -8.669, 0, 1.47)
    put("motel_handtuchhalter", -1.671, -7.288, -90, 1.299)
end

return Clubs
