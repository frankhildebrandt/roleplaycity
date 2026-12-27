local Doors = require("games.linden.placements.polizei.tueren")
local Furniture = require("games.linden.placements.polizei.moebel")

local function cell(wing, x, number)
    wing:place("polizei_zellenfront", {x = x, z = -2.42})
    wing:place("polizei_zelle_0" .. number, {x = x - .70, z = -2.336, lift = 2.507})
    Doors.place(wing, x - .70, -2.618)
    wing:place("polizei_zellenlicht", {x = x, z = -4.145, lift = 2.982})
    wing:place("polizei_sanitaermodul", {x = x + .965, z = -5.731})
    wing:place("polizei_sichtschutz", {x = x + .941, z = -4.137})
    wing:place("polizei_fliesenbild", {x = x - 1.579, z = -5.03, yaw = 90, lift = 1.56})

    local bedding = Furniture.mount(wing, "polizei_pritsche", x - 1.072, -5.03, 90)
    bedding:place("polizei_kopfkissen", {x = .688, lift = .47})
    bedding:place("polizei_wolldecke", {x = -.671, lift = .47})
end

return function(site)
    site:place("polizei_gewahrsam", {x = 3.08, z = -11, lift = 2.63})
    local wing = Furniture.mount(site, "polizei_zellentrakt", 2.84, -11.32)
    wing:place("polizei_ausgang", {x = .24, z = -.08, lift = 2.625, yaw = 180})
    wing:row("polizei_zellenlicht", {x = -3.32, z = -1.133, count = 3, dx = 3.32, lift = 2.982})
    for i = 1, 3 do cell(wing, (i - 2) * 3.32, i) end
end
