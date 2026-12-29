-- Cutler & Pike. Measurements run from the centre of the glazed entrance.
local function window(place, side, line)
    local x = side * 4.23
    place("zweitfaden_podest", x, -0.91)
    place(line .. "puppe_links", x - 0.72, -0.93, 14, 0.456)
    place(line .. "puppe_rechts", x + 0.68, -0.89, -11, 0.456)
    place("zweitfaden_truhe", x + side*1.72, -0.9, side*5, 0.456, 0.83)
    place("zweitfaden_stapel", x - side*1.73, -0.89, -side*11, 0.456)
    local accessory = side < 0 and "motel_koffer" or "mode_salon_havn_bueste"
    place(accessory, x + side*1.72, -0.9, -side*8, 0.881)
end

local function checkout(place)
    local top = 1.032
    place("mode_salon_havn_kasse", 3, -3)
    place("autohaus_terminal", 2.45, -2.97, 0, top)
    place("mode_salon_kartenleser", 3, -2.76, -9, top)
    place("restaurant_klingel", 1.9, -2.93, 0, top)
    place("zweitfaden_stapel", 4.01, -3.04, -8, top)
end

-- The rails screen both fitting areas from the street. Enter from the central aisle.
local function fitting(place, side, rack)
    local x = side * 4.47
    place(rack, x, -8.42)
    place("mode_haus_matte", x, -10.21)
    place("mode_haus_spiegel", x, -11.85, 0, 0.1)
    place("mode_haus_haken", side*6.86, -9.84, -side*90, 1.52)
    place("mode_haus_bank", side*6.35, -10.75, -side*90)
    place("zweitfaden_stoffbilder", side*2.35, -11.85, 0, 1.26, 0.84)
end

return function(objects, origin)
    local room = objects:group(origin)
    local floor = (origin.y or objects.height(origin.x, origin.z)) + (origin.lift or 0) + 0.01
    local function place(id, x, z, yaw, lift, scale)
        local u = room.x + room.c*x + room.s*z
        local v = room.z - room.s*x + room.c*z
        room:place(id, {x=x, z=z, yaw=yaw, scale=scale, lift=floor-objects.height(u,v)+(lift or 0)})
    end

    local women, men = "mode_salon_seide_", "mode_salon_havn_"
    window(place, -1, "mode_salon_wind_")
    window(place, 1, men)
    checkout(place)

    place(women .. "staender_kleider", -6.33, -3.71, 90)
    place(women .. "staender_blazer", -6.33, -6.47, 90)
    place(men .. "teppich", -3.35, -4.74, 90)
    place(men .. "tisch", -3.35, -4.74, 90, 0.008)
    place(men .. "staender_anzug", 6.33, -3.71, -90)
    place(men .. "staender_mantel", 6.33, -6.47, -90)
    place(men .. "teppich", 3.42, -6.06)
    place(men .. "tisch", 3.42, -6.06, 0, 0.008)
    place(men .. "bueste", 2.799, -6.06, -12, 0.821)
    fitting(place, -1, women .. "staender_blazer")
    fitting(place, 1, men .. "staender_anzug")

    place("mode_haus_muster", 0, -11.85, 0, 1.52)
    place("zweitfaden_tisch", 0, -11.02)
    place("zweitfaden_naehmaschine", 0.23, -11.05, 0, 0.84)
    place("zweitfaden_stapel", -0.69, -11.12, 11, 0.84)
    place("polizei_schreibtischlampe", 0.89, -11.24, -45, 0.84)
end
