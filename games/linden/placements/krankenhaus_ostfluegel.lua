-- The old side threshold is the local origin. +X runs through the hall towards the new exit.
local Doors = require("games.linden.placements.schiebetueren")
local Furniture = require("games.linden.placements.polizei.moebel")
local floor = .023

local function folders(group, x, z, yaw, lift)
    for i, angle in ipairs({5, -4, 0}) do
        group:place("krankenhaus_aufnahmemappe", {x = x, z = z, yaw = yaw + angle, lift = lift + (i - 1) * .034})
    end
end

-- Keep a 90 cm aisle alongside the desk, including the wall's impact rail.
local function office(wing)
    local item = wing:place("polizei_schreibtisch", {x = 3.43, z = -3.075, yaw = 90, scale = .94, lift = floor})
    local desk = wing.world:group({x = item.x, z = item.z, yaw = math.deg(item.yaw)})
    local top = floor + .761 * item.scale
    desk:place("polizei_drehstuhl", {x = -.09, z = 1.09, yaw = 180, lift = floor})
    desk:place("krankenhaus_wartestuhl", {x = -.14, z = -1, lift = floor})
    desk:place("krankenhaus_bildschirm", {x = .06, z = -.13, yaw = -9, lift = top})
    desk:place("krankenhaus_tastatur", {x = .01, z = .2, yaw = -3, lift = top})
    desk:place("polizei_schreibtischlampe", {x = .67, z = -.24, yaw = -38, lift = top})
    desk:place("krankenhaus_becher", {x = .56, z = .21, lift = top})
    desk:place("krankenhaus_klemmbrett", {x = -.55, z = .208, yaw = 8, lift = top})
    folders(desk, -.66, -.186, -6, top)
    wing:place("krankenhaus_bild", {x = 3.87, z = -1.244, yaw = 180, lift = 1.99})
    wing:place("krankenhaus_gruenpflanze", {x = 5.025, z = -3.56, lift = floor})
end

local function archive(wing)
    local shelf = Furniture.mount(wing, "polizei_regal", .86, -2.89, 90, floor)
    for i, count in ipairs({5, 3, 5, 3}) do
        shelf:row("polizei_ordner", {x = .531, z = .01, count = count, dx = -.099,
                                     lift = floor + .19 + (i - 1) * .42})
    end
    folders(shelf, -.31, .015, 90, floor + .61)
    shelf:place("krankenhaus_blumen", {x = .39, lift = floor + 1.908})
end

local function washroom(wing)
    wing:place("polizei_wc", {x = 4.95, z = 3.28, yaw = -90, lift = floor})
    wing:place("polizei_papierhalter", {x = 4.11, z = 3.948, yaw = 180, lift = .63})
    wing:place("krankenhaus_haltegriff", {x = 4.73, z = 3.948, yaw = 180, lift = .78})
    wing:place("polizei_waschbecken", {x = 1.56, z = 3.664, yaw = 180, lift = floor})
    wing:place("polizei_spiegel", {x = 1.56, z = 3.95, yaw = 180, lift = 1.205})
    wing:place("krankenhaus_spender", {x = 2.185, z = 3.938, yaw = 180, lift = 1.31})
    wing:place("motel_handtuchhalter", {x = 2.963, z = 3.93, yaw = 180, lift = 1.63})
    wing:place("krankenhaus_gruenpflanze", {x = 1.132, z = 1.795, lift = floor})
    wing:place("krankenhaus_bild", {x = 5.407, z = 2.56, yaw = -90, lift = 1.96, scale = .74})
end

return function(site)
    Furniture.register(site.world)
    local wing = Furniture.mount(site, "krankenhaus_ostfluegel", 8.66, -3.12)
    wing:place("krankenhaus_ostdach", {lift = 3.64})
    wing:place("krankenhaus_ostweg", {})
    wing:row("krankenhaus_blumenkasten", {x = 2.079, z = 4.91, dx = 2.179, count = 2, lift = .008})
    wing:place("krankenhaus_schild_buero", {x = 1.69, z = -.982, lift = 2.91})
    wing:place("krankenhaus_schild_wc", {x = 3.65, z = .982, yaw = 180, lift = 2.91})
    wing:place("krankenhaus_schild_ausgang", {x = 5.43, yaw = -90, lift = 2.93})
    Doors.place(wing, "krankenhaus_buerotuer", {x = 1.69, z = -.82, lift = .018}, 1.289)
    Doors.place(wing, "polizei_wc_tuer", {x = 3.65, z = .82, yaw = 180, lift = .018}, 1.289)
    office(wing)
    archive(wing)
    washroom(wing)
    return wing
end
