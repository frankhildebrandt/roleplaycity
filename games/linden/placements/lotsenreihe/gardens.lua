local Gardens = {}

local function rose(h, x, z, fence)
    h:put("lotsen_rosen", x, z, 0, -.012)
    if fence then h:put("lotsen_zaun", x, z+.65, 0, -.012) end
end

local function planter(h, x, z, flower)
    if flower == "hortensie" then
        h:put("polizei_topf", x, z, 0, -.012)
        h:put("polizei_hortensie", x, z, 31, .520)
    elseif flower == "gras" then
        h:put("kneipe_pflanzfass", x, z, 0, -.012)
        h:put("kneipe_strandhafer", x, z, -13, .498)
    else
        h:put("motel_kuebel", x, z, 0, -.012)
        h:put("motel_strandrose", x, z, 7, .443)
    end
end

local function bed(h, x, z)
    h:put("shop_blumenkasten", x, z, 0, -.012)
    h:put("shop_strandblumen", x, z, 0, .458)
end

local function privacy(h, x, z, count)
    for i = 0, count-1 do h:put("lotsen_sichtschutz", x, z-i*2.7, 90, -.012) end
end

local function chairs(h, x, z, yaw)
    local seating = h:at(h:put("motel_beistelltisch", x, z, yaw))
    seating:put("kneipe_windlicht", 0, 0, 0, .557)
    for _, side in ipairs({-1, 1}) do seating:put("lotsen_deckstuhl", side*1.013, .15, -side*22) end
end

-- Keep all poles and furniture outside the sweep of both the entrance and the garden door.
function Gardens.thresholds(h, spec, offset)
    h:put("lotsen_klinker", spec.x, .882, 0, -.012)
    h:put("motel_fussmatte", spec.x, .586, 0, .002)
    local porch = h:put("motel_wandleuchte", spec.x+offset, .006, 0, 1.997, .86)
    h:light(porch, .088, .462, 4.68, .68, true)

    local rear = spec.rear
    local depth = rear.z-.13
    local lantern = h:put("kneipe_wandlaterne", rear.x-rear.w/2-.411, depth-.005, 180, 2.048, .84)
    h:light(lantern, .123, .518, 4.55, .81, true)
    for _, x in ipairs(rear.single and {-1.6, 1.6} or {-4.8, -1.6, 1.6, 4.8}) do
        h:put("lotsen_deck", x, depth-2.005, 0, -.012)
    end
end

function Gardens.kutter(h)
    rose(h, -2.533, .868, true)
    h:put("lotsen_inselrad", -.19, .719, -7, -.012)
    planter(h, 3.343, .957, "gras")

    chairs(h, -1.546, -12.045, 180)
    h:put("lotsen_waesche", -1.254, -16.325, -6, -.012)
    h:put("motel_bank", 2.662, -13.138, -90)
    h:put("lotsen_zaun", -3.755, -11.793, 90, -.012)
    privacy(h, 3.742, -12.17, 2)
    rose(h, 2.413, -16.751)
end

function Gardens.boje(h)
    rose(h, -2.63, .855, true)
    h:put("lotsen_zaun", 2.609, 1.499, 0, -.012)
    planter(h, 2.142, .683, "hortensie")
    planter(h, 3.17, .761)
    h:put("baudi_hof_giesskanne", 1.478, .812, -23, -.012)

    h:put("motel_bank", 1.961, -12.436, 180)
    h:put("motel_beistelltisch", 1.934, -13.744)
    h:put("restaurant_buch", 1.934, -13.744, 156, .557)
    h:put("lotsen_deckstuhl", 2.142, -14.929, -14)
    h:put("baudi_hof_pflanztisch", -2.757, -16.941, 17, -.012)
    h:put("baudi_hof_lavendel", -3.321, -16.769, 17, .808)
    h:put("baudi_hof_giesskanne", -2.136, -17.131, 46, .808)
    privacy(h, 4.105, -13.126, 2)
    rose(h, 2.556, -18.047)
    bed(h, -.391, -18.001)
end

function Gardens.brise(h)
    planter(h, -4.066, .719)
    rose(h, .044, .882, true)
    h:put("motel_bank", 2.571, .694, 0, -.012)
    planter(h, 4.062, .774, "hortensie")
    h:dine(-1.309, -15.243, 90, false)
    h:put("lotsen_inselrad", 3.738, -15.461, 82, -.012)
    h:put("lotsen_zaun", -3.649, -18.709, 90, -.012)
    h:put("lotsen_zaun", 3.645, -18.641, 90, -.012)
    rose(h, -1.927, -19.577)
    rose(h, 1.954, -19.577)
    planter(h, -3.842, -14.419, "gras")
end

function Gardens.fjord(h)
    rose(h, -4.704, .924)
    rose(h, -2.308, .889)
    h:put("motel_bank", .891, .771, 0, -.012)
    planter(h, 2.872, .738, "hortensie")
    planter(h, 6.023, .941, "gras")

    h:put("lotsen_segeldach", -3.203, -16.735)
    h:dine(-3.203, -16.735, 0, true)
    h:put("baudi_hof_blumenampel", -5.532, -16.719, 0, 1.877)
    h:put("baudi_hof_blumenampel", -.875, -16.719, 0, 1.877)
    chairs(h, 4.885, -17.412, 153)
    privacy(h, 6.723, -16.041, 3)
    rose(h, -4.741, -21.61, true)
    rose(h, -2.315, -21.61, true)
    rose(h, 4.387, -21.77, true)
    h:put("lotsen_zaun", -6.321, -20.765, 90, -.012)
    planter(h, -.274, -19.341, "gras")
end

function Gardens.sund(h)
    planter(h, -5.93, .942, "hortensie")
    h:put("lotsen_inselrad", -1.867, .688, 4, -.012)
    bed(h, .017, .693)
    rose(h, 2.157, .848, true)
    rose(h, 4.517, .889, true)
    h:put("lotsen_segeldach", -3.261, -17.746)
    chairs(h, -3.344, -17.732, 180)
    h:put("motel_bank", 4.895, -16.351, 180)
    h:put("lotsen_deckstuhl", 4.166, -18.462, 19)
    h:put("motel_beistelltisch", 5.341, -18.324)
    h:put("kneipe_windlicht", 5.341, -18.324, 0, .557)
    h:put("lotsen_waesche", 3.81, -21.778, 9, -.012)
    rose(h, -4.754, -22.48, true)
    rose(h, -2.378, -22.48, true)
    h:put("lotsen_zaun", 6.56, -21.437, 90, -.012)
    planter(h, -.572, -20.089, "hortensie")
end

return Gardens
