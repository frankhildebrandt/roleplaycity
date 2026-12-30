local Klint = require("games.linden.klint.plan")
local Paths = require("games.linden.island.paths")
local Places = require("games.linden.places")
local Roads = require("games.linden.island.roads")
local Atlas = {
    extent = 512,
    name = "Lindenholm", bounds = {left = -4100, right = 4100, top = -7100, bottom = 4000},
    roads = Roads.all, journey = Roads.journey, venues = require("games.linden.island.venues"),
    stations = require("games.linden.island.stations").list,
}

-- A single continuous shoreline, including the cut-ins at the three ferry basins.
Atlas.coast = Paths.curve({
    -1300,-6690, -1010,-6830, -810,-6740, -490,-6340, -120,-6010, 620,-6280,
    1180,-6230, 970,-5890, 1930,-5350, 2620,-5470, 2550,-4950, 1840,-4550,
    2350,-4190, 3050,-4450, 3150,-3780, 2800,-3200, 3150,-2820, 3320,-2390,
    3300,-2140, 3300,-1880, 3770,-1490, 3910,-1050, 3410,-1150, 3230,-790,
    2680,-520, 2530,160, 3130,380, 3460,150, 3710,510, 2920,1010, 3110,1610,
    2550,2010, 1770,2120, 1530,2660, 1910,3140, 1450,3280, 1200,2920,
    900,3140, 780,3650, 610,3660, 280,3660, 70,3550, -380,3660,
    -1240,3350, -1540,2750, -2470,2520, -2780,1920, -2220,1650, -2670,1270,
    -3620,1490, -3850,930, -3390,230, -2990,-190, -3480,-360, -3680,-510,
    -3680,-930, -3920,-1270, -3530,-1630, -3660,-2250, -3420,-2840,
    -3810,-3460, -3550,-3950, -3940,-4670, -3120,-5210, -2910,-5740,
    -2240,-6100, -1730,-5680, -1680,-6220,
}, true)
Atlas.lakes = {Paths.curve({
    1340,-2540, 1660,-2700, 1830,-2440, 2090,-2310, 1930,-2010,
    2250,-1800, 1980,-1640, 1530,-1940, 1600,-2200, 1340,-2300,
}, true)}

-- Travel yaw is the camera heading in radians. All arrivals have a clear pedestrian approach.
local function stop(id, name, desc, x, z, yaw, pitch)
    return {id = id, name = name, description = desc, x = x, z = z, yaw = yaw or 0, pitch = pitch}
end

Atlas.stops = {
    stop("kai", "Lindenkai", "Café Linde · Geldautomat", 0, 6, 0),
    stop("markt", "Alter Markt", "Uhrturm und Markthalle", -5, -52, -0.10, -0.15),
    stop("kap", "Nordkap", "Leuchtturm am Kap", -952, -6513, -0.06, -0.10),
    stop("pass", "Tannenpass", "Forststation am Pass", -914, -4001, 0.13),
    stop("gipfel", "Adlerhöhe", "Aussicht über das Bergland", -2066, -3429, 2.17, 0.02),
    stop("forst", "Tannengrund", "Waldsiedlung am Westhang", -2894, -2680, 0.44, 0.01),
    stop("see", "Silbersee", "Seehaus und Badebucht", 1303, -2386, 0.06, 0.04),
    stop("muehle", "Mühlgrund", "Windmühle und Höfe", 686, -1510, 0.23, -0.08),
    stop("west", "Westhafen", "Fischerdorf und Mole", -3582, -694, -1.08),
    stop("bad", "Oststrand", "Dünen und Strandbad", 3233, -2084, 1.23),
    stop("marsch", "Salzmarsch", "Höfe im Weideland", 864, 1606, -0.6),
    stop("sued", "Südhafen", "Fährkai und Werft", 426, 3574, 2.56),
}

local function plot(id, name, use, x, z, w, d)
    local lot = stop(id, name, use, x, z)
    lot.w, lot.d = w, d
    return lot
end

Atlas.plots = {
    plot("B01", "Nordlicht", "Berggasthof", -1586,-5270, 84,108),
    plot("B02", "Fichtenrain", "Forstbetrieb", -2990,-2670, 88,116),
    plot("B03", "Seegärten", "Ferienhäuser", 813,-2920, 138,94),
    plot("B04", "Am Mühlbach", "Landwirtschaft", 779,-1400, 146,140),
    plot("B05", "Stadttor", "Wohnen und Läden", -255,72, 94,86),
    plot("B06", "Ostend", "Werkstatt und Handel", 388,77, 116,88),
    plot("B07", "Südweiden", "Reiterhof", -1400,1600, 144,168),
    plot("B08", "Werftstraße", "Hafenwirtschaft", 568,3392, 114,100),
}

Atlas.klint = Klint
Atlas.ports = {
    {x = -3590, z = -700, name = "Westhafen", target = "Sandö", dx = -1, dz = 0},
    {x = 420, z = 3590, name = "Südhafen", target = "Klint", dx = 0, dz = 1},
}
Atlas.reservations = {
    {id = "sando", name = "Sandö", x = -11520, z = -700, w = 8600, d = 9500},
}

local function group(id, name, targets)
    return {id = id, name = name, targets = targets}
end

-- Each island has its own destinations. Only the ferry connects them.
local lindenholm = {name = Atlas.name, bounds = Atlas.bounds, groups = {
    group("stops", "Orte", Atlas.stops),
    group("buildings", "Gebäude", Atlas.venues),
    group("plots", "Bauflächen", Atlas.plots),
    group("sights", "Sehenswürdigkeiten", Places.sights),
    group("leisure", "Unterhaltung", Places.leisure),
}}
local klint = {name = "Klint", bounds = Klint.bounds, groups = {
    group("stops", "Orte", Klint.districts),
    group("buildings", "Gebäude", Klint.buildings),
    group("sights", "Sehenswürdigkeiten", Klint.sights),
    group("leisure", "Unterhaltung", Klint.leisure),
}}
Atlas.islands = {lindenholm, klint}

Atlas.targets = {}
for _, island in ipairs(Atlas.islands) do
    for _, category in ipairs(island.groups) do
        for _, target in ipairs(category.targets) do
            assert(not Atlas.targets[target.id])
            Atlas.targets[target.id] = target
        end
    end
end

-- The ferry leaves from the port. Swimmers in distress come ashore at the refuge.
lindenholm.port, lindenholm.refuge = Atlas.targets.sued, Atlas.targets.bad
klint.port, klint.refuge = Atlas.targets.klint, Atlas.targets.klint

-- Open sea separates the islands, so the north-south position identifies them.
function Atlas.island(point)
    return point.z > 10000 and klint or lindenholm
end

-- Keep the return on the current island. Convert map headings to player yaw only for the refuge.
function Atlas.fallback(point, preferred)
    local home = Atlas.island(point)
    if preferred and Atlas.island(preferred) == home then return preferred end
    local site = home.refuge
    return {x = site.x, z = site.z, yaw = -site.yaw}
end

return Atlas
