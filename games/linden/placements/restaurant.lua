-- Kutter & Klee. The origin is the centre of the street entrance, facing +Z.
local rooms = require("games.linden.placements.restaurant.raeume")
local tableTop = 0.771

local function furniture(objects)
    local function register(id, seats)
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or seats
    end
    register("restaurant_stuhl", {{z = 0.035}})
    register("restaurant_bank", {{x = -0.46, z = 0.0725}, {x = 0.46, z = 0.0725}})
    register("polizei_drehstuhl", {{z = 0.0725}})
    register("polizei_wc", {{z = 0.116}})
end

local function frame(site, item)
    return site.world:group({x = item.x, z = item.z, yaw = math.deg(item.yaw)})
end

local function setting(group, x, side, distance)
    local mat = group:place("restaurant_tischset", {
        x = x, z = side * distance, yaw = side == 1 and 0 or 180, lift = tableTop,
    })
    local place = frame(group, mat)
    local base = tableTop + 0.0034
    place:place("restaurant_teller", {lift = base})
    place:place("restaurant_serviette", {lift = base + 0.011})
    place:place("restaurant_gabel", {x = -0.197, lift = base})
    place:place("restaurant_messer", {x = 0.178, lift = base})
    place:place("restaurant_loeffel", {x = 0.229, lift = base})
    place:place("restaurant_glas", {x = 0.182, z = -0.238, lift = tableTop})
end

local function bouquet(group, x, z, y)
    group:place("restaurant_vase", {x = x, z = z, lift = y})
    group:place("restaurant_strandflieder", {x = x, z = z, lift = y + 0.142, scale = 0.324})
end

local function dining(site, x, z, yaw, style)
    local round = style == "round"
    local id = round and "restaurant_rundtisch" or "restaurant_tisch"
    local group = frame(site, site:place(id, {x = x, z = z, yaw = yaw}))
    for _, side in ipairs({-1, 1}) do
        local bench = side == 1 and style == "booth"
        if bench then group:place("restaurant_bank", {z = 0.99, yaw = 180}) end
        for _, u in ipairs(round and {0} or {-0.46, 0.46}) do
            if not bench then
                group:place("restaurant_stuhl", {
                    x = u, z = side * (round and 0.99 or 0.92), yaw = side == 1 and 180 or 0,
                })
            end
            setting(group, u, side, round and 0.326 or 0.29)
        end
    end
    group:place("restaurant_menue", {x = round and 0.33 or 0.09, lift = tableTop})
    bouquet(group, round and -0.32 or -0.117, 0, tableTop)
end

local function salon(site)
    dining(site, -6.03, -2.72, -90, "booth")
    dining(site, -6.03, -7.08, -90, "booth")
    dining(site, 5.57, -2.72, 90, "round")
    dining(site, 5.36, -7.08, 0, "family")
    for _, side in ipairs({-1, 1}) do dining(site, side * 2.24, -5.14, 0, "round") end
end

local function reception(site)
    local desk = frame(site, site:place("restaurant_empfang", {x = -2.52, z = -2.04, yaw = 23}))
    local book = desk:place("restaurant_buch", {x = -0.065, z = -0.093, lift = 1.091, yaw = 167})
    frame(desk, book):place("restaurant_stift", {x = -0.179, z = 0.028, lift = 1.14, yaw = -21})
    desk:place("restaurant_klingel", {x = 0.443, z = 0.157, lift = 1.091})
    bouquet(desk, -0.525, 0.101, 1.091)
end

local function china(site, x, z, y, count)
    for i = 0, count - 1 do site:place("restaurant_teller", {x = x, z = z, lift = y + 0.016 * i}) end
end

local function sideboard(site, x)
    site:place("restaurant_anrichte", {x = x, z = -10.14})
    site:row("restaurant_flasche", {x = x - 0.754, z = -10.104, lift = 2.158, count = 5, dx = 0.178})
    site:row("restaurant_vorrat", {x = x + 0.24, z = -10.103, lift = 2.158, count = 3, dx = 0.246})
    site:row("restaurant_krug", {x = x - 0.7, z = -10.103, lift = 1.596, count = 2, dx = 0.339})
    site:row("restaurant_glas", {x = x + 0.063, z = -10.064, lift = 1.596, count = 6, dx = 0.152})
    china(site, x - 0.58, -10.026, 1.018, 5)
    site:place("restaurant_menue", {x = x + 0.02, z = -10.018, lift = 1.018})
    bouquet(site, x + 0.653, -10.03, 1.018)
end

local function pass(site)
    site:place("restaurant_ausgabe", {z = -10.14, lift = 2.244})
    for i = -1, 1 do
        local x = 2 * i
        site:place("restaurant_passmodul", {x = x, z = -10.14})
        site:place("restaurant_bruecke", {x = x, z = -10.14, lift = 1.08})
        site:row("restaurant_waermelampe", {x = x - 0.399, z = -10.14, lift = 1.733, count = 2, dx = 0.798})
    end
    for _, x in ipairs({-2.389, -1.619, -0.399, 0.399}) do
        site:place("restaurant_teller", {x = x, z = -10.04, lift = 1.08})
        site:place("restaurant_dorsch", {x = x, z = -10.04, lift = 1.091, yaw = x * 71})
    end
    china(site, 1.417, -10.09, 1.08, 5)
    site:place("restaurant_klingel", {x = 2.378, z = -9.923, lift = 1.08})
    for _, x in ipairs({-6.264, 6.264}) do sideboard(site, x) end
end

local function planter(site, x, z)
    site:place("restaurant_kasten", {x = x, z = z})
    site:row("restaurant_strandflieder", {x = x - 0.72, z = z, lift = 0.489,
             count = 4, dx = 0.48, yaw = x * 35})
end

local function frontage(site)
    site:place("restaurant_schild", {z = 0.469, lift = 3.113})
    site:place("restaurant_wappen", {z = 0.314, lift = 4.288})
    site:place("restaurant_tafel", {x = 2.19, z = 1.68, yaw = -18})
    site:place("restaurant_bild", {x = 7.48, z = -5.08, lift = 1.538, yaw = -90})
    site:place("restaurant_markise", {x = -9.55, z = -0.432, lift = 2.543, scale = 0.57})
    planter(site, -9.55, -0.103)
    for _, side in ipairs({-1, 1}) do
        site:place("restaurant_tuerfluegel", {x = side * 1.216, z = 0.846, yaw = -90})
        site:place("restaurant_laterne", {x = side * 1.924, z = 0.205, lift = 1.709})
        site:place("restaurant_markise", {x = side * 5.2, z = 0.316, lift = 2.349})
        for _, x in ipairs({4.02, 6.38}) do planter(site, side * x, 0.58) end
    end
end

local function kitchen(site)
    local units = {"kuehlschrank", "spuelmaschine", "spuele", "arbeitstisch", "herd",
                   "herd", "arbeitstisch", "arbeitstisch", "ofen"}
    for i, unit in ipairs(units) do
        site:place("restaurant_" .. unit, {x = -6.6 + (i - 1) * 1.2, z = -13.017})
    end
    site:place("restaurant_abzug", {x = -1.2, z = -12.912, lift = 2.109})
    site:place("restaurant_anlieferung", {x = 5.45, z = -13.856, lift = 3.125, yaw = 180, scale = 0.94})
    site:place("restaurant_anlieferung", {x = 5.45, z = -13.464, lift = 2.916, scale = 0.94})
    for _, x in ipairs({3.608, 7.034}) do
        site:place("restaurant_laterne", {x = x, z = -13.84, lift = 1.787, yaw = 180})
    end
    for _, x in ipairs({-4.24, 1.159}) do
        site:place("restaurant_bord", {x = x, z = -13.31, lift = 1.548})
        site:row("restaurant_vorrat", {x = x - 0.831, z = -13.315, lift = 1.8865, count = 4, dx = 0.252})
        site:row("restaurant_flasche", {x = x + 0.256, z = -13.316, lift = 1.8865, count = 4, dx = 0.193})
    end
    site:place("restaurant_topf", {x = -2.085, z = -13.219, lift = 0.961})
    site:place("restaurant_deckel", {x = -2.085, z = -13.219, lift = 1.156})
    site:place("restaurant_pfanne", {x = -0.885, z = -12.815, lift = 0.961, yaw = 23})
    site:place("restaurant_topf", {x = -0.315, z = -13.219, lift = 0.961})
    site:place("restaurant_brett", {x = 0.602, z = -12.92, lift = 0.92})
    site:place("restaurant_kochmesser", {x = 0.653, z = -12.826, lift = 0.963, yaw = -4})
    for i = 0, 2 do
        site:place("restaurant_zitrone", {x = 0.436 + i * 0.128, z = -12.995, lift = 0.963, yaw = 55 + i * 36})
    end
    site:place("restaurant_krug", {x = -3.324, z = -13.134, lift = 0.92})
    china(site, -2.798, -12.951, 0.92, 3)
    site:row("restaurant_vorrat", {x = 1.627, z = -13.169, lift = 0.92, count = 3, dx = 0.239})
end

local function lighting(site)
    local lamps = {}
    local function pendant(x, z, height, scale)
        local item = site:place("restaurant_pendel", {x = x, z = z, lift = height or 2.61, scale = scale})
        lamps[#lamps + 1] = item
    end
    for _, side in ipairs({-1, 1}) do
        pendant(side * 5.92, -2.72)
        pendant(side * 5.7, -7.08)
        pendant(side * 2.24, -5.14)
        pendant(side * 2.96, -11.64)
    end
    for _, z in ipairs({-2.29, -5.1, -7.91}) do pendant(-9.57, z, 2.3984, 0.64) end
    return function(renderer, _, player)
        if player then
            for _, lamp in ipairs(lamps) do
                lamp.distance = (lamp.x - player.x)^2 + (lamp.z - player.z)^2
            end
            table.sort(lamps, function(a, b) return a.distance < b.distance end)
        end
        for i = 1, 8 do
            local lamp = lamps[i]
            renderer:light(lamp.x, lamp.y - 0.04, lamp.z, 4.28 * lamp.scale, 0xffc780, 0.69)
        end
    end
end

-- With no origin, install the seat definitions for standalone furniture only.
return function(objects, origin)
    furniture(objects)
    if not origin then return end
    local site = objects:group(origin)
    site:place("restaurant_haus", {})
    frontage(site)
    reception(site)
    salon(site)
    rooms(site)
    pass(site)
    kitchen(site)
    return lighting(site)
end
