local Doors = require("games.linden.placements.schiebetueren")
local Furniture = require("games.linden.placements.polizei.moebel")

local function workstation(site)
    local desk = Furniture.mount(site, "polizei_schreibtisch", -3.55, -3.6, 0, 0.01)
    local top = 0.771
    desk:place("polizei_drehstuhl", {z = 0.94, lift = 0.01, yaw = 180})
    desk:place("shop_bestellmonitor", {z = -0.19, lift = top})
    desk:place("krankenhaus_tastatur", {z = 0.186, lift = top})
    desk:place("shop_lieferschein", {x = 0.52, z = 0.169, lift = top, yaw = -10})
    desk:place("polizei_becher", {x = -0.44, z = 0.17, lift = top, yaw = 15})
    desk:place("polizei_schreibtischlampe", {x = -0.708, z = -0.23, yaw = 38, lift = top})
end

local function office(site, door)
    Doors.place(site, door or "shop_buerotuer", {x = -1.275, z = -1.84, yaw = 90}, 1.41)
    workstation(site)
    local files = Furniture.mount(site, "polizei_regal", -4.3, -0.356, 180, 0.01)
    for i, count in ipairs({10, 5, 8, 4}) do
        files:row("polizei_ordner", {x = -0.53, z = 0.01, count = count, dx = 0.099, lift = 0.2 + (i - 1) * 0.42})
    end
    site:place("shop_pinnwand", {x = -5.19, z = -2.825, lift = 1.24, yaw = 90})
    site:place("polizei_wanduhr", {x = -5.19, z = -1.277, lift = 1.628, yaw = 90})
end

local function washroom(site, door)
    Doors.place(site, door or "shop_wctuer", {x = 1.275, z = -1.84, yaw = -90}, -1.41)
    site:place("polizei_wc", {x = 2.37, z = -4.078, lift = 0.01})
    site:place("polizei_papierhalter", {x = 1.594, z = -3.771, yaw = 90, lift = 0.66})
    site:place("polizei_waschbecken", {x = 4.903, z = -2.75, yaw = -90, lift = 0.01})
    site:place("polizei_spiegel", {x = 5.159, z = -2.75, yaw = -90, lift = 1.204})
    site:place("krankenhaus_spender", {x = 5.155, z = -3.365, yaw = -90, lift = 1.28})
    site:place("shop_abfalleimer", {x = 4.96, z = -1.795, yaw = -90, lift = 0.01})
end

-- Flowers, pictures and towels. They stand on the desk, on the walls and in the corners of both rooms.
local function homely(site)
    site:place("blumenvase", {x = -2.866, z = -3.839, lift = 0.781})
    site:place("tulpen", {x = -2.866, z = -3.839, lift = 0.865})
    local print = "shop_bild_deich"
    if site.z > 10000 then print = site.x < 400 and "klint_bild_gezeiten" or "klint_bild_viadukt" end
    site:place(print, {x = -2.55, z = -0.096, lift = 1.54, yaw = 180, scale = 0.518})
    site:place("krankenhaus_gruenpflanze", {x = -2.075, z = -3.865, lift = 0.01})
    site:place("motel_handtuchhalter", {x = 5.15, z = -1.794, yaw = -90, lift = 1.356})
    site:place("shop_waschhinweis", {x = 5.186, z = -1.794, yaw = -90, lift = 1.493})
    site:place("krankenhaus_gruenpflanze", {x = 4.667, z = -0.655, lift = 0.01, yaw = 125, scale = 0.82})
end

-- The original stand-alone shop opens into the yard. Embedded wings can end at a party wall. A tenant
-- names its own door leaves and decorates the walls itself.
return function(shop, lights, depth, enclosed, tenant)
    Furniture.register(shop.world)
    local shell = shop:place("shop_anbau", {z = -(depth or 10.12)})
    shell.enclosed = enclosed
    local wing = shop.world:group({x = shell.x, z = shell.z, yaw = math.deg(shell.yaw)})
    if not enclosed then
        wing:place("shop_ausgang", {z = -4.49, lift = 2.623})
        wing:place("shop_wandlampe", {z = -4.72, yaw = 180, lift = 2.414})
    end
    wing:place("polizei_zellenlicht", {z = -2.29, lift = 2.9015})
    for _, side in ipairs({-1, 1}) do
        local lamp = wing:place("polizei_deckenlicht", {x = 3.08 * side, z = -2.44, lift = 2.4})
        if lights then lights[#lights + 1] = {x = lamp.x, y = lamp.y, z = lamp.z} end
    end
    office(wing, tenant and tenant.office)
    washroom(wing, tenant and tenant.washroom)
    if not tenant then homely(wing) end
end
