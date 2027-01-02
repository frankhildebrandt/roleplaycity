-- Thornvane. The counter and the weapon displays belong to the building, the other goods are placed here.
return function(objects, origin)
    local site = objects:group(origin)
    site:place("lindwurm_matte", {z = -0.75, lift = 0.011})
    for _, side in ipairs({-1, 1}) do site:place("zweitfaden_podest", {x = side*4.23, z = -0.91, lift = 0.01}) end

    site:place("klint_kasse", {x = 2.45, z = -2.97, lift = 1.03})
    site:place("mode_salon_kartenleser", {x = 3, z = -2.76, lift = 1.03, yaw = -9})

    site:place("mode_salon_wind_staender_parka_en", {x = -3.4, z = -9.2, lift = 0.01})
    site:place("mode_salon_wind_regal_en", {x = -4.4, z = -11.55, lift = 0.01})
    site:place("mode_salon_wind_regal_en", {x = 4.4, z = -11.55, lift = 0.01})
    site:place("mode_salon_wind_tisch_en", {x = 3.9, z = -8.3, lift = 0.01})
    site:row("inselgut_taukiste", {x = 6.45, z = -6.4, yaw = -90, lift = 0.01, count = 2, dx = 1})
    site:place("klint_bild_werft", {x = 0, z = -11.89, lift = 1.3})
    site:place("motel_koffer", {x = 5.6, z = -0.89, lift = 0.466, yaw = -9})
end
