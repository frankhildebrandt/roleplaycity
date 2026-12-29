local interior = require("games.linden.places.stories.interior")

-- Two parallel lanes leave the gate, one across the weighbridge and one for the return journey.
local function entry(site, light)
    site:place("story_hof", {})
    for side = -1, 1, 2 do
        site:row("story_blechwand", {x = -39, z = 36*side, count = 14, dx = 6})
        site:row("story_blechwand", {x = 42, z = 9*side, yaw = 90, count = 5, dz = 6*side})
    end
    site:row("story_blechwand", {x = -42, z = -33, yaw = -90, count = 12, dz = 6})
    local gate = site:place("story_schrottklippe", {x = 42, yaw = 90})
    for side = -1, 1, 2 do light(gate, 5.84*side, 6.62, .68, 6.36, 0xffb145, .82) end
    site:place("story_waage", {x = 23.486, z = -2})
    site:place("story_anzeige", {x = 16.09, z = 1.316, yaw = 111})
    site:row("baudi_hof_poller", {x = 15.783, z = -5.28, count = 2, dx = 15.4})
    site:row("baudi_hof_poller", {x = 36, z = .801, count = 3, dx = 1.816})
end

local function office(site, light)
    local room, shell = interior(site, "story_annahme", {x = 23.1, z = -8.94})
    room:place("story_wiegescheine", {x = -.35, z = .206, lift = 1.176, yaw = 12})
    room:place("polizei_funkgeraet", {x = 2.701, z = .025, lift = 1.176, yaw = 139})
    room:place("polizei_schreibtisch", {x = .55, z = -2.91, lift = .036, yaw = 180})
    room:place("polizei_drehstuhl", {x = .55, z = -3.968, lift = .036})
    room:place("polizei_notebook", {x = .38, z = -2.908, yaw = 180, lift = .797})
    room:place("story_wiegescheine", {x = 1.159, z = -2.971, lift = .797, yaw = 172})
    room:place("polizei_schreibtischlampe", {x = -.115, z = -2.632, lift = .797, yaw = 229})
    room:place("polizei_stuhl", {x = .56, z = -1.902, yaw = 180, lift = .036})
    room:place("polizei_wanduhr", {x = .66, z = -5.512, lift = 1.92})
    room:place("polizei_regal", {x = -2.848, z = -5.292, lift = .036})
    for i = 0, 2 do
        room:row("polizei_ordner", {x = -3.39, z = -5.292, count = 8-i*2, dx = .099, lift = .226+i*.42})
    end
    room:place("moewenhof_kommode", {x = 3.42, z = -5.216, lift = .036})
    room:place("polizei_kaffeeautomat", {x = 3.608, z = -5.166, lift = .798})
    room:place("polizei_becher", {x = 2.911, z = -5.098, lift = .798})
    room:place("polizei_wartebank", {x = 4.12, z = -2.563, yaw = -90, lift = .036})
    for _, x in ipairs({-2.31, 2.28}) do
        local lamp = room:place("polizei_deckenlicht", {x = x, z = -2.76, lift = 2.703})
        light(lamp, 0, -.2, 0, 4.71, 0xffdeb4, .94)
    end
    light(shell, 1, 3.05, .91, 5.872, 0xffdd9b, .99)
end

local function heaps(site)
    for i = 0, 3 do
        site:place(i % 2 == 0 and "story_bergeisen" or "story_bergmuell",
                   {x = -31.3, z = -25.72+17.14*i, yaw = 6+91*i, scale = 1.076})
    end
    site:place("story_bergeisen", {x = -13.46, z = -25.72, yaw = -13})
    site:place("story_bergmuell", {x = -13.8, z = 25.82, yaw = -17, scale = 1.069})
    site:place("story_bergmuell", {x = -14.3, z = 10.281, yaw = 174, scale = .897})
    site:place("story_bergeisen", {x = 1.75, z = 26.48, yaw = 96, scale = .91})
    site:place("story_magnetkran", {x = -13.057, z = -11.81, yaw = -8})
    site:place("story_sortierband", {x = -1.63, z = 10.28})
    site:row("story_restmuell", {x = -17.51, z = 2.62, yaw = 6, count = 3, dx = 2.23})
    site:row("story_reifen", {x = -20.79, z = -12.64, yaw = 91, count = 4, dz = 2.04})
    site:place("story_sperrmuell", {x = -17.613, z = -5.67, yaw = -8})
end

local function storage(site)
    for i = 0, 3 do
        local rack = interior(site, "baudi_haus_hochregal", {x = 12.35+i*3.23, z = -33.78})
        rack:place("baudi_haus_holzpaket", {lift = .18})
        rack:row("story_altpapier", {x = -.68, lift = 1.68, count = 2-i%2, dx = 1.36})
        if i ~= 2 then rack:place("baudi_haus_holzpaket", {lift = 3.18}) end
    end
    site:row("story_altpapier", {x = 15.46, z = -28.49, count = 3, dx = 1.21})
    site:place("baudi_haus_hubwagen", {x = 17.28, z = -26.83, yaw = 17})
end

local function sorting(site, light)
    local roof = site:place("story_sortierdach", {x = 21.93, z = 27.8, yaw = 180})
    for j, kind in ipairs({"metall", "pappe", "glas"}) do
        site:place("story_" .. kind, {x = 21.93+(2-j)*7.65, z = 26.207, yaw = 180})
        light(roof, (j-2)*7.65, 5.44, 2.79, 8.31, 0xffdfa2, .92)
    end
    site:row("story_reifen", {x = 37.25, z = 17.27, yaw = 90, count = 6, dz = 2.21})
    site:row("story_sperrmuell", {x = 1.16, z = -26.31, count = 3, dx = 4.12})
    site:place("ganghof_werkbank", {x = 12.63, z = 10.81, yaw = -90})
    site:place("kneipe_barhocker", {x = 11.29, z = 10.49, yaw = 91})
    site:place("story_restmuell", {x = 10.76, z = 13.466})
    site:place("story_restmuell", {x = 6.673, z = 12.421, yaw = 27})
    site:place("story_sperrmuell", {x = 3.47, z = 23.974, yaw = 174})
    site:place("baudi_markt_stammtisch", {x = 30.1, z = -23.42})
    site:place("story_stamm", {x = 30.1, z = -22.14, yaw = 180})
    site:place("story_stamm", {x = 30.1, z = -24.69})
    site:place("polizei_becher", {x = 29.45, z = -23.22, lift = .773})
    site:place("ganghof_skat", {x = 30.16, z = -23.5, lift = .773, yaw = -22})
end

return function(objects, origin, light)
    local site = objects:group(origin)
    entry(site, light)
    office(site, light)
    heaps(site)
    storage(site)
    sorting(site, light)
    for _, pair in ipairs({{33, -10}, {31, -27}, {10, -16}, {-18, -6}, {9, 8}, {-18, 19}, {35, 18}}) do
        local lamp = site:place("baudi_hof_leuchte", {x = pair[1], z = pair[2], yaw = 90, scale = 1.47})
        light(lamp, 0, 4.54, 0, 14.37, 0xffdc9e, 1.08)
    end
end
