-- Klint clothes shops share one plan. Measurements run from the centre of the glazed entrance.
-- Each shop sets the dolls in its windows, a prop beside them and the racks along both walls.
-- A bust needs the free half of a Havn table.
local seide, havn, wind, fund = "mode_salon_seide_", "mode_salon_havn_", "mode_salon_wind_", "mode_salon_fundstueck_"
local designs = {
    klintcutler = {
        dolls = {wind, havn}, props = {"motel_koffer", havn .. "bueste"}, house = {havn, havn},
        west = {seide .. "staender_kleider_en", seide .. "staender_blazer_en"},
        east = {havn .. "staender_anzug_en", havn .. "staender_mantel_en"}, bust = {2.799, -6.06, -12},
    },
    klintstoop = {
        dolls = {fund, fund}, props = {"motel_koffer", "zweitfaden_stapel"}, house = {fund, fund},
        west = {fund .. "staender_denim_en", "zweitfaden_jeans"},
        east = {fund .. "staender_shirts_en", "zweitfaden_kleider"},
    },
    klintoffgrain = {
        dolls = {havn, wind}, props = {havn .. "bueste", "motel_koffer"}, house = {havn, wind},
        west = {havn .. "staender_mantel_en", seide .. "staender_kleider_en"},
        east = {wind .. "staender_parka_en", wind .. "staender_fleece_en"}, bust = {-3.35, -4.12, 78},
    },
}

local function window(place, side, line, prop)
    local x = side * 4.23
    place("zweitfaden_podest", x, -0.91)
    place(line .. "puppe_links", x - 0.72, -0.93, 14, 0.456)
    place(line .. "puppe_rechts", x + 0.68, -0.89, -11, 0.456)
    place("zweitfaden_truhe", x + side*1.72, -0.9, side*5, 0.456, 0.83)
    place("zweitfaden_stapel", x - side*1.73, -0.89, -side*11, 0.456)
    place(prop, x + side*1.72, -0.9, -side*8, 0.881)
end

local function checkout(place)
    local top = 1.032
    place("klint_ladentheke", 3, -3)
    place("klint_kasse", 2.45, -2.97, 0, top)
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

return function(objects, site)
    local origin, design = site.origin, designs[site.id]
    local room = objects:group(origin)
    local floor = (origin.y or objects.height(origin.x, origin.z)) + (origin.lift or 0) + 0.01
    local function place(id, x, z, yaw, lift, scale)
        local u = room.x + room.c*x + room.s*z
        local v = room.z - room.s*x + room.c*z
        room:place(id, {x=x, z=z, yaw=yaw, scale=scale, lift=floor-objects.height(u,v)+(lift or 0)})
    end

    for i, side in ipairs({-1, 1}) do window(place, side, design.dolls[i], design.props[i]) end
    checkout(place)

    local left, right = unpack(design.house)
    place(design.west[1], -6.33, -3.71, 90)
    place(design.west[2], -6.33, -6.47, 90)
    place(left .. "teppich", -3.35, -4.74, 90)
    place(left .. "tisch_en", -3.35, -4.74, 90, 0.008)
    place(design.east[1], 6.33, -3.71, -90)
    place(design.east[2], 6.33, -6.47, -90)
    place(right .. "teppich", 3.42, -6.06)
    place(right .. "tisch_en", 3.42, -6.06, 0, 0.008)
    local bust = design.bust
    if bust then place(havn .. "bueste", bust[1], bust[2], bust[3], 0.821) end
    fitting(place, -1, design.west[2])
    fitting(place, 1, design.east[1])

    place("mode_haus_muster_en", 0, -11.85, 0, 1.52)
    place("zweitfaden_tisch", 0, -11.02)
    place("zweitfaden_naehmaschine", 0.23, -11.05, 0, 0.84)
    place("zweitfaden_stapel", -0.69, -11.12, 11, 0.84)
    place("polizei_schreibtischlampe", 0.89, -11.24, -45, 0.84)
end
