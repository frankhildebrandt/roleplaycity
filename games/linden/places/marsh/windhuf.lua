local function paddock(site)
    -- The four-metre gap faces the tie-up yard. Leave a clear riding line between jumps.
    for i = 0, 4 do
        site:put("marsch_koppel", 11 + i*4, -26)
        site:put("marsch_koppel", 27 - i*4, -2, 180)
    end
    for i = 0, 5 do
        if i ~= 4 then site:put("marsch_koppel", 9, -24 + i*4, -90) end
        site:put("marsch_koppel", 29, -4 - i*4, 90)
    end
    site:put("marsch_sprung", 16.3, -15.1, 16)
    site:put("marsch_sprung", 23.6, -19.3, -12)
    site:put("marsch_fuchs", 15.1, -6.5, 23)
    site:put("marsch_fuchs", 23.6, -9.1, 159, 0, .93)
    site:put("marsch_heu", 26.4, -4.1, -24)
    site:put("marsch_trog", 19.7, -3.08, 180)
    site:put("inselgut_bank_weiss", 12.4, .18, 180)
    site:put("inselgut_bank_weiss", 16.6, .18, 180)
end

local function tack(site)
    site:put("marsch_kammer", -1.65, -20.2, 90, 2.66)
    site:put("marsch_sattel", -5.57, -19.15, 74, .028)
    site:put("marsch_sattel", -5.7, -21.02, 99, .028)
    site:put("marsch_zaumzeug", -3.891, -18.072, 180, .882)
    site:put("inselgut_bank", -4.29, -22.27, 0, .028)
    site:pendant(-4.2, -20.18, 3.96)
end

return function(site)
    site:put("marsch_stall", 0, -9)
    site:put("marsch_windhuf", 0, -8.84, 0, 4.27)
    for i = 0, 2 do
        local z = -11.48 - 4.10*i
        site:put("marsch_box", 1.96, z, -90, .024)
        if i < 2 then site:put("marsch_box", -1.96, z, 90, .024) end
        site:pendant(0, z, 3.96)
    end
    tack(site)
    paddock(site)
    for _, sign in ipairs({-1, 1}) do
        site:lantern(sign*4.29, -8.96, 0)
        site:put("ganghof_rosen", sign*5.36, -8.32)
    end
    site:put("inselgut_bank", -6.44, -3.19, 84)
    site:put("ganghof_hofbaum", -8.12, -3.5, 17)
    site:put("eigenheim_bollerwagen", -4.23, -6.41, 12)
    site:put("marsch_heu", 5.3, -5.97, 90)
    site:put("marsch_heu", 5.46, -4.41, 75)
    site:put("marsch_heu", 5.37, -5.18, 86, 1.02)
end
