-- The bench stands in view of the sales room, behind the pane beside the counter.
local function dispensary(place)
    place("lindwurm_rezeptur", 6.1, -3.2)
    place("lindwurm_flaschen", 5.55, -3.3, 0, .92)
    place("lindwurm_waage", 6.5, -3.35, 11, .92)
    place("lindwurm_moerser", 6.98, -3.05, 30, .92)
    place("krankenhaus_klemmbrett", 6.15, -2.9, 8, .92)
    place("krankenhaus_hocker", 6.1, -4.3, 180)
    place("krankenhaus_waschplatz", 5.1, -6.35)
    place("krankenhaus_spender", 5.98, -6.68, 0, 1.2)
    place("krankenhaus_schrank", 6.85, -6.37)
    place("lindwurm_regal", 8.55, -6.48)
    place("lindwurm_ziehschrank", 9.27, -3.1, -90)
    place("lindwurm_ziehschrank", 9.27, -1.5, -90)
end

local function storeroom(place)
    for i = 0, 3 do place("lindwurm_ziehschrank", 3.95+1.54*i, -7.4, 180) end
    place("polizei_kuehlschrank", 9.2, -9.68)
    for _, x in ipairs({-.55, .84, 3.36, 4.75}) do place("polizei_regal", x, -9.87) end
    for _, shelf in ipairs({{-.55, 1.1}, {3.36, .68}}) do
        for i = 0, 5 do place("polizei_ordner", shelf[1]-.5+.1*i, -9.85, 0, shelf[2]) end
    end
    for _, x in ipairs({.84, 4.75}) do
        for _, lift in ipairs({.68, 1.1}) do
            place("lindwurm_flaschen", x-.3, -9.85, 0, lift)
            place("lindwurm_salbe", x+.32, -9.85, 0, lift)
        end
    end
    place("lindwurm_verband", -.25, -9.85, 0, .68)
    place("lindwurm_verband", 3.55, -9.85, 0, 1.1)
    place("krankenhaus_rollwagen", -2.5, -9.1, 90)
end

-- The night hatch sits outside in front of the window to Marktgasse, see scenery/hatches.lua.
local function nightRoom(place)
    place("eigenheim_kojenbett", -5.5, -9.5, 90)
    place("polizei_schreibtisch", -9.2, -8.72, 90)
    place("polizei_drehstuhl", -8.25, -8.72, -90)
    place("polizei_schreibtischlampe", -9.33, -8.05, 60, .77)
    place("lindwurm_moerser", -9.3, -9.38, 0, .77)
    place("krankenhaus_klemmbrett", -9.05, -8.75, 84, .77)
    place("polizei_waschbecken", -8.6, -7.28, 180)
    place("polizei_spiegel", -8.6, -7.01, 180, 1.18)
    place("krankenhaus_gruenpflanze", -9.3, -7.4, 0, 0, .8)
    place("eigenheim_oelzeug", -6.6, -7.01, 180)
    place("polizei_wanduhr", -5.1, -7.01, 180, 1.75, .7)
end

return function(place, light)
    dispensary(place)
    storeroom(place)
    nightRoom(place)
    for _, spot in ipairs({{4.6, -3.3}, {7.6, -3.3}}) do
        light(place("lindwurm_kugelleuchte", spot[1], spot[2], 0, 3.588), -1.08, 5.2, .52)
    end
    for _, x in ipairs({-7.6, -5, -.9, 2.9, 6.7}) do
        light(place("mode_haus_raumlicht", x, -8.5, 0, 3.485), -.12, 4.9, .48)
    end
end
