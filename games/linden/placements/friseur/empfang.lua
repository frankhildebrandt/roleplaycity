local function reception(site, floor)
    local top = floor + 1.04
    site:place("friseur_empfang", {x = 3.74, z = -2.39, lift = floor})
    site:place("friseur_kasse", {x = 3.34, z = -2.498, lift = top})
    site:place("friseur_terminal", {x = 3.213, z = -2.138, lift = top, yaw = -17})
    site:place("restaurant_klingel", {x = 2.763, z = -2.22, lift = top})
    site:place("friseur_terminbuch", {x = 4.011, z = -2.51, lift = top, yaw = 169})
    site:place("restaurant_stift", {x = 3.857, z = -2.533, lift = top + 0.053, yaw = -9})
    site:place("restaurant_vase", {x = 4.813, z = -2.34, lift = top})
    site:place("restaurant_strandflieder", {x = 4.813, z = -2.34, lift = top + 0.142, scale = 0.49})
end

local function waiting(site, floor)
    site:place("friseur_wartebank", {x = -6.114, z = -2.161, lift = floor, yaw = 90})
    site:place("friseur_couchtisch", {x = -4.226, z = -2.161, lift = floor})
    site:place("krankenhaus_zeitschrift", {x = -4.33, z = -2.187, lift = floor + 0.484, yaw = -68})
    site:place("polizei_becher", {x = -4.122, z = -1.984, lift = floor + 0.484, yaw = 24})
end

-- A small triptych over the bench, full-size prints on both outside walls.
local function collection(site, floor)
    for i, id in ipairs({"friseur_schnitt", "friseur_farbe", "friseur_bart"}) do
        site:place(id, {x = -6.674, z = -1.329 - (i - 1) * 0.832, lift = floor + 1.352, yaw = 90, scale = 0.733})
        for _, side in ipairs({-1, 1}) do
            site:place(id, {x = side * 6.945, z = -4.667 - (i - 1) * 1.858, lift = floor + 1.233, yaw = side * 90})
        end
    end
end

-- Stagger the products and linen so the shelves still read clearly from the street.
local function retail(site, floor)
    site:place("friseur_regal", {x = 6.628, z = -2.132, lift = floor, yaw = -90})
    for i, height in ipairs({0.646, 1.026, 1.406, 1.786}) do
        for j = -1, 1 do
            local model = (i + j) % 3 == 0 and "friseur_tuecher" or "friseur_pflege"
            site:place(model, {x = 6.376, z = -2.132 + j * 0.422, lift = floor + height, yaw = -90})
        end
    end
end

return function(site, floor)
    reception(site, floor)
    waiting(site, floor)
    collection(site, floor)
    retail(site, floor)
    site:place("krankenhaus_gruenpflanze", {x = -2.838, z = -1.267, lift = floor, yaw = -31})
    site:place("krankenhaus_gruenpflanze", {x = 5.669, z = -1.237, lift = floor, yaw = 31})
end
