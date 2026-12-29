local Paths = require("games.linden.island.paths")
local roads, journey = {}, {meters = 0, minutes = 0}
local widths = {main = 8.6, street = 7, ["local"] = 6.4, trail = 3.8}

-- Split at junctions, even on continuous roads. Average speeds include slower town traffic.
local function add(kind, name, coords, speed, width)
    local straight = kind == "street" and not width
    local points = Paths.curve(coords, false, straight and 0 or 3)
    local meters = Paths.length(points)
    roads[#roads + 1] = {
        kind = kind, name = name, points = points,
        width = width or widths[kind], bend = width ~= nil, meters = meters, speed = speed,
    }
    if speed then
        journey.meters = journey.meters + meters
        journey.minutes = journey.minutes + meters * 0.06 / speed
    end
end

add("main", "Kapstraße", {
    -960,-6570, -960,-6290, -1110,-6020, -1430,-5790, -1500,-5570, -1500,-5190,
}, 62)
add("main", "Kammstraße", {
    -1500,-5190, -1500,-4960, -1090,-4740, -835,-4610, -705,-4370,
    -920,-4160, -920,-4030,
}, 48)
add("main", "Tannenpass", {
    -920,-4030, -920,-3850, -790,-3650, -250,-3550, 40,-3260, 440,-3120, 440,-2850,
}, 53)
add("main", "Talstraße", {
    440,-2850, 440,-2600, 240,-2300, 300,-2080, 680,-1840, 680,-1540,
}, 67)
add("main", "Mühlenweg", {
    680,-1540, 680,-1180, 440,-950, 60,-810, -108,-570, -108,-280,
}, 65)
add("main", "Stadtring West", {-108,-280, -108,280}, 32)
add("main", "Marschchaussee", {
    -108,280, -108,510, 100,850, 710,1150, 870,1380, 870,1600,
}, 66)
add("main", "Deichstraße", {
    870,1600, 870,1900, 615,2160, 215,2430, 190,2790, 420,3110, 420,3330,
}, 67)
add("main", "Am Fährkai", {420,3330, 420,3590}, 28)

local function link(name, coords) add("local", name, coords) end
link("Hochwald", {-1500,-5190, -1880,-5140, -2200,-5100, -2430,-4770, -2990,-4710, -3200,-4320,
                  -3050,-3870, -3150,-3420, -2900,-2980, -2900,-2680})
link("Alte Forststraße", {-2900,-2680, -2900,-2290, -2500,-2090, -2110,-1580, -2110,-1260})
link("Fischerweg", {-2110,-1260, -2550,-1100, -2810,-860, -3180,-700, -3590,-700})
link("Westbogen", {-2110,-1260, -2110,-830, -1820,-430, -1360,-360, -1160,-130, -660,12, -192,12})
link("Weidenring", {-2110,-1260, -1580,-1550, -1270,-1430, -810,-1770, -170,-1630,
                     270,-1540, 680,-1540})
link("Seestraße", {440,-2850, 1070,-2850, 1300,-3000, 1760,-3250, 2160,-3140,
                    2410,-2750, 2560,-2280, 2760,-2090, 3240,-2090})
link("Uferallee", {3240,-2090, 3240,-1900, 2940,-1620, 2440,-1320, 2260,-870,
                   1870,-550, 1700,-200, 1350,12})
link("Osttor", {1350,12, 880,12, 680,-150, 320,12, 208,12})
link("Salzwiesen", {870,1600, 1420,1740, 1710,1590, 2080,980, 1880,430, 1350,12})
link("Südspange", {-108,280, -530,630, -710,1070, -1300,1310, -1300,1600, -1300,1870,
                    -900,2190, -750,2750, -190,3210, 185,3330, 420,3330})
add("trail", "Gipfelpfad", {-920,-4030, -1250,-3850, -1550,-3900, -1750,-3730,
                             -1990,-3570, -2060,-3410})
add("trail", "Seeweg", {440,-2850, 830,-2580, 1000,-2370, 1300,-2390})
require("games.linden.places.stories.paths")(add)
require("games.linden.places.cape.plan").trails(add)
require("games.linden.places.summer.trails")(add)
add("trail", "Sielpfad", {
    1462.1875,1698.28125, 1438,1810, 1478,1948, 1445,2090, 1508,2240, 1514,2420, 1514,2504,
})
for _, z in ipairs({-186, -110, -42, 12, 61, 128}) do
    add("street", "Altstadt", {-192,z, 208,z})
end
for _, x in ipairs({-192, -49, 32, 108, 208}) do
    if x == -49 or x == 32 then
        add("street", "Marktgasse", {x,-186, x,-42})
        add("street", "Gartenweg", {x,61, x,x == 32 and 128 or 208})
    else
        add("street", "Stadtring", {x,x == -192 and -110 or -186, x,208})
    end
end
add("street", "Kaiweg", {300,3470, 555,3470})
add("street", "Werft", {360,3370, 360,3560})
add("street", "Hafenbecken", {490,3370, 490,3560})
for _, lane in ipairs(require("games.linden.island.streets.bends")) do
    add("street", lane[1], lane[3], nil, lane[2])
    roads[#roads].bank = lane.bank or 3.5
end
require("games.linden.places.fishery.shore").trails(add)
require("games.linden.places.woodland.grounds").paths(add)
return {all = roads, journey = journey}
