local function windows(place)
    for _, x in ipairs({-4.75, -.4}) do
        place("lindwurm_podest", x, -.68)
        place("lindwurm_auslage", x, -.68, 0, .44)
    end
    place("krankenhaus_gruenpflanze", 1.5, -.85, 0, 0, .85)
end

-- Customers stand towards the street. The bandages and tins on show are the ones for sale.
local function counter(place)
    local x, z, top = -3, -4.35, 1
    place("lindwurm_theke", x, z)
    place("autohaus_terminal", x-1.35, z-.06, 0, top)
    place("mode_salon_kartenleser", x-.84, z+.2, -7, top)
    place("lindwurm_verband", x+.1, z+.16, -6, top)
    place("lindwurm_salbe", x+.92, z+.18, 9, top)
    place("restaurant_klingel", x+1.55, z+.16, 0, top)
    place("lindwurm_waage", x+2.3, z-.08, -8, top)
    place("restaurant_vase", x-2.42, z+.05, 0, top)
    place("restaurant_strandflieder", x-2.42, z+.05, 0, top+.142, .75)
end

return function(place, light)
    windows(place)
    counter(place)
    place("lindwurm_matte", -7.45, -2.55, -45)
    place("lindwurm_schubladen", -3.9, -6.44)
    place("lindwurm_regal", -8.3, -6.48)
    place("lindwurm_regal", -.06, -6.5, 0, 0, .88)
    place("lindwurm_regal", 2.24, -4, -90, 0, .88)
    place("mode_haus_bank", -9.42, -5.05, 90)
    for _, spot in ipairs({{-7.7, -4.3}, {-4.6, -2.45}, {-.9, -2.45}, {-4.6, -5.45}, {-.9, -5.45}}) do
        light(place("lindwurm_kugelleuchte", spot[1], spot[2], 0, 3.588), -1.08, 5.4, .5)
    end
end
