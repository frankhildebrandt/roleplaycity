local function beds(site)
    -- Separate cutting lanes and a cross path keep the full depth of every bed in reach.
    local colours = {"mohn", "malven", "sonnen", "malven", "mohn", "sonnen", "mohn"}
    for i, colour in ipairs(colours) do
        for j, z in ipairs({-4.9, -8.9, -15.75, -19.75}) do
            site:put("marsch_" .. colour, 4.2 + i*2.85, z, (i+j)%2*180)
        end
    end
    for i = 0, 3 do
        site:put("eigenheim_heidehecke", 9.46 + i*2.57, -25.42)
    end
    site:put("inselgut_bank_weiss", 10.77, -24.24)
    site:put("inselgut_bank_weiss", 15.26, -24.24)
end

local function glass(site)
    site:put("marsch_glashaus", 0, -11.4)
    site:put("marsch_farbenrain", 0, -11.23, 0, 2.959)
    for _, sign in ipairs({-1, 1}) do
        local x, yaw = sign*2.62, -sign*90
        site:put("baudi_hof_pflanztisch", x, -14.62, yaw, .024)
        site:put("baudi_hof_pflanztisch", x, -19.62, yaw, .024)
        site:put("baudi_hof_margeriten", x, -14, yaw, .844)
        site:put("baudi_hof_petunien", x, -15.23, yaw, .844)
        site:put("baudi_hof_lavendel", x, -19.01, yaw, .844)
        site:put("baudi_hof_giesskanne", x, -20.31, yaw, .844)
        site:put("baudi_hof_blumenampel", sign*2.91, -13.4, yaw, 1.949)
        site:put("baudi_hof_blumenampel", sign*2.91, -21.4, yaw, 1.949)
        site:put("baudi_hof_toepfe", x, -17.14, yaw, .024)
        site:put("ganghof_rosen", sign*2.87, -10.77)
    end
    site:put("baudi_hof_saatgut", -2.63, -22.65, 0, .024)
    for _, z in ipairs({-13.4, -17.4, -21.4}) do site:pendant(0, z, 2.851, 0xffe6be) end
end

return function(site)
    beds(site)
    glass(site)
    site:put("marsch_hofkasse", -4.67, -4.91)
    site:put("blumenvase", -5.57, -4.72, 0, .99)
    site:put("tulpen", -5.57, -4.72, 16, 1.074)
    site:put("baudi_hof_giesskanne", -3.847, -5.15, 19, .99)
    site:put("inselgut_bank_weiss", -8.12, -6.73, 78)
    site:put("ganghof_hofbaum", -9.51, -7.24, 27)
    site:put("inselgut_rad_mint", -8.65, -3.75, -32)
    site:put("eigenheim_bollerwagen", 4.25, -5.37, 32)
    for _, x in ipairs({-2.46, 2.46}) do
        local lamp = site:put("eigenheim_wegleuchte", x, -2.21)
        site:light(lamp, .846, 0, 4.76, 0xffbe71, .72, true)
    end
end
