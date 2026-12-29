-- Two place settings fit the window seats, four the booths and the tasting table.
local Dining = {}
local top = 0.783

local function setting(group, x, side, radius, wine)
    local z = radius * side
    local yaw = side == 1 and 0 or 180
    group:place("restaurant_glas", {x = x + side*.198, z = z - side*.206, lift = top, yaw = yaw})
    if wine then
        group:place("restaurant_serviette", {x = x, z = z, lift = top, yaw = yaw})
        return
    end
    group:place("restaurant_teller", {x = x, z = z, lift = top, yaw = yaw})
    group:place("restaurant_serviette", {x = x, z = z, lift = top+.011, yaw = yaw})
    group:place("restaurant_gabel", {x = x - side*.195, z = z, lift = top, yaw = yaw})
    group:place("restaurant_messer", {x = x + side*.19, z = z, lift = top, yaw = yaw})
end

function Dining.table(site, x, depth, yaw, style)
    local round, wine = style == "round", style == "wine"
    local item = site:place(round and "restaurant_rundtisch" or "restaurant_tisch",
                            {x = x, z = -depth, yaw = yaw, lift = .012})
    local group = site.world:group({x = item.x, z = item.z, yaw = math.deg(item.yaw)})
    for _, side in ipairs({-1, 1}) do
        local booth = style == "booth" and side == 1
        if booth then group:place("restaurant_bank", {z = .995, yaw = 180, lift = .012}) end
        for _, u in ipairs(round and {0} or {-.49, .49}) do
            if not booth then
                group:place("restaurant_stuhl", {x = u, z = side*(round and .99 or .93),
                                                yaw = side == 1 and 180 or 0, lift = .012})
            end
            setting(group, u, side, round and .326 or .292, wine)
        end
    end
    if round then
        group:place("pizzeria_kerze", {x = -.317, lift = top})
        group:place("pizzeria_rotwein", {x = .342, lift = top})
    else
        group:place("pizzeria_laeufer", {lift = top})
        group:place("pizzeria_kerze", {z = .251, lift = top+.004})
        group:place("pizzeria_rotwein", {x = -.13, z = .222, lift = top+.004})
        group:place(wine and "pizzeria_rotwein" or "pizzeria_moewenrot", {z = -.117, lift = top+.004})
    end
end

function Dining.room(site, light)
    for _, side in ipairs({-1, 1}) do
        for _, depth in ipairs({1.94, 4.78}) do
            Dining.table(site, side*7.06, depth, side*90, "booth")
            light(site:place("restaurant_pendel", {x = side*7.06, z = -depth, lift = 2.34}), -.04, 4.65, .67)
        end
        Dining.table(site, side*3.17, 2.6, 90, "round")
        light(site:place("restaurant_pendel", {x = side*3.17, z = -2.6, lift = 2.34}), -.04, 4.58, .69)
    end
    site:place("pizzeria_karte", {x = -1.666, z = -7.143, lift = 1.572})
    site:place("restaurant_anrichte", {x = 4.79, z = -6.79, lift = .012})
    site:row("pizzeria_rotwein", {x = 4.13, z = -6.76, lift = 2.17, count = 8, dx = .178})
    site:row("restaurant_krug", {x = 4.2, z = -6.74, lift = 1.608, count = 2, dx = .339})
    site:row("restaurant_glas", {x = 4.85, z = -6.71, lift = 1.608, count = 6, dx = .152})
    site:place("pizzeria_basilikum", {x = 4.14, z = -6.66, lift = 1.03})
    for i = 0, 3 do
        site:place("restaurant_teller", {x = 5.27, z = -6.66, lift = 1.03+i*.016})
    end
    site:place("restaurant_panorama", {x = 7.24, z = -7.17, lift = 1.32, scale = .69})
end

return Dining
