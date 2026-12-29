local function machinery(site)
    site:put("marsch_pumpenhaus", 3, -6)
    site:put("marsch_klinkensiel", 3, -5.866, 0, 3.077)
    for _, sign in ipairs({-1, 1}) do
        local x = 3 + sign*2.689
        site:put("marsch_pumpe", x, -10.302, -sign*15, .024)
        site:pendant(x, -9.421, 4.103, 0xffe9b9)
        site:lantern(3 + sign*1.805, -5.958, 0)
    end
    site:put("ganghof_werkbank", 6.06, -13.016, 0, .024)
    site:put("inselgut_bank", -.36, -13.33, 0, .024)
    site:put("ganghof_seekarte", 7.876, -12.236, -90, 1.295)
    site:put("ganghof_fahrrad", 6.36, -5.21, 12)
end

local function crossing(site)
    local deck = site:put("marsch_steg", -10, -24)
    for _, sign in ipairs({-1, 1}) do
        site:put("marsch_sieltor", -10, -24, sign*90)
        local z = -24 + 8.12*sign
        local turn = sign == 1 and 0 or 180
        for _, x in ipairs({-24.7, -16.7, -3.3, 4.7, 12.7}) do
            site:put("marsch_kaimauer", x, z, turn + 180)
        end
        site:put("kneipe_rettungsring", -5.58, z + .196*sign, turn, .817)
        local light = site:put("eigenheim_wegleuchte", -8.48, -24 + sign*9.68)
        site:light(light, .858, 0, 5.22, 0xffc475, .86, true)
    end
    -- Read from the walkway and from the bank. Both staves use the dry deck datum.
    for _, p in ipairs({{-4.41, -20.11, -90}, {-15.45, -25.26, 90}}) do
        local bed = site.group:preview("marsch_pegel", {x = p[1], z = p[2]})
        local gauge = site:put("marsch_pegel", p[1], p[2], p[3], deck.y - bed.y)
        site:light(gauge, 1.374, .194, 4.62, 0xffd06a, .68, true)
    end
end

return function(site)
    machinery(site)
    crossing(site)
    site:put("inselgut_bank_weiss", -4.85, -12.949, 180)
    site:put("inselgut_bank_weiss", -17.76, -12.929, 180)
    site:put("inselgut_taukiste", -15.68, -14.485, -12)
    site:put("inselgut_reusen", 13.2, -13.28, 29)
end
