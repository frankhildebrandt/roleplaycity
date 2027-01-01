-- Model origins are front thresholds in metres. Arrivals face the door from the pavement.
local function venue(id, name, description, x, z, distance, yaw, door, pitch)
    local angle = math.rad(yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local offset = door or 0
    return {
        id = id, name = name, description = description, pitch = pitch,
        origin = {x = x, z = z, yaw = yaw or 0}, distance = distance,
        x = x + s * distance + c * offset, z = z + c * distance - s * offset, yaw = -angle,
    }
end

local function store(id, name, description, x, z, distance, yaw, style)
    local site = venue(id, name, description, x, z, distance, yaw)
    site.service, site.style = style and "shop" or "salon", style
    return site
end

local venues = {
    venue("shop", "Korn & Koje", "Brunnenplatz · Laden und Bankservice", 88, 1, 5.6),
    venue("restaurant", "Kutter & Klee", "Restaurant am Alten Markt", 18, -53, 5.8),
    venue("krankenhaus", "Klinik Lindenholm", "Stadtring West · Tattooentfernung am Empfang", -140, -122, 6.5),
    venue("autohaus", "Autohaus", "Schauraum am Osttor", 252, -4, 10.6),
    venue("kneipe", "Kuttermond", "Westhafen · Kneipe und Geldautomat", -3551, -711, 5.5),
    venue("motel", "Motel Strandläufer", "Oststrand · Motel und Geldautomat", 3116, -2118, 17),
    venue("stadt", "Stadtwache", "Polizei in der Altstadt Ost", 143, -59, 11.6, 0, 0, -0.225),
    venue("land", "Landwache", "Polizei in Mühlgrund", 657, -1480, 8, 90, -1.45),
    venue("posten", "Hafenposten", "Polizei am Südhafen", 438, 3553, 8, -90, -1.55),
    venue("baudi", "Baudi", "Westbogen · Baumarkt und Geldautomat", -243, -26, 13, 0, 0, -0.10),
    store("fundstueck", "Fundstück", "Kaiweg · günstig · Geldautomat", 330, 3457, 6, 0, 1),
    store("wind", "Wind und Wetter", "Outdoor am Lindenkai · Mittelklasse", 24, 31, 5.4, 180, 2),
    store("seide", "Saum & Seide", "Am Alten Markt · gehoben", -35, -98, 6, 180, 3),
    store("havn", "Atelier Havn", "Couture am Oststrand · exklusiv", 3148, -2072, 8, 180, 4),
    store("friseur", "Küstenschnitt", "Friseur am Lindenkai", -24, 31, 5.4, 180),
}

for _, studio in ipairs(require("games.linden.tattoos.studios")) do
    local site = venue(studio.id, studio.name, studio.description, studio.x, studio.z, studio.distance, studio.yaw)
    site.service = "tattoo"
    venues[#venues + 1] = site
end

local studio = venue("lichtflut", "Lichtflut", "Musik und Film · Seestraße am Oststrand", 3112, -2070, 8, 180)
studio.service = "music"
venues[#venues + 1] = studio

local warehouse = venue("speicher", "Speicher 7", "Tonstudio · Fischerweg im Westhafen", -3490, -680, 8, 180)
warehouse.service = "music"
venues[#venues + 1] = warehouse

-- Leave room for a full group to arrive outside the front wall.
local function home(id, name, description, x, z, yaw)
    local site = venue(id, name, description, x, z, 6, yaw)
    site.fixed = true
    venues[#venues + 1] = site
end

home("deichhaus", "Deichhaus", "Haus am Südhafen · Mittelklasse", 349, 3385, 90)
home("kuestenvilla", "Küstenvilla", "Exklusive Villa am Nordkap", -972, -6564, 90)
home("moewenhof", "Möwenhof", "Vier 2-Zimmer-Wohnungen am Stadtring", -203, -143, 90)
home("lotsenreihe", "Lotsenreihe", "Preiswerte Reihenhäuser am Kaiweg", 389, 3459)
home("zwillingshaus", "Zwillingshaus", "Zwei Haushälften am Stadtring · gehoben", 219, 157, -90)
home("gaengeviertel", "Gängeviertel", "Gangtreffs im Seilerhof und Zinkhof", 219, -145, -90)

venues[#venues + 1] = venue("waescherei", "Wäscherei Wattfein", "Osttor · Annahme und Ausgabe", 244, 23, 6.1, 180, 0, -.18)

local pizzeria = venue("pizzeria", "Pizzeria Glutmöwe", "Färbergasse · Holzofen und Weinkeller",
                       41, 188, 6.8, -90, 0, -0.14)
pizzeria.fixed, pizzeria.floorName = true, "Weinkeller"
venues[#venues + 1] = pizzeria

local thrift = venue("zweitfaden", "Zweitfaden", "Secondhandmode am Kanalweg", -54, 51.5, 4.7)
thrift.service, thrift.fixed = "shop", true
-- Only the sales floor and the changing room share the clothing editor.
function thrift.sales(x, z)
    return math.abs(x) < 8.9 and z < -0.5 and z > -10.65
        or x > -5.15 and x < -1.05 and z <= -10.65 and z > -16.4
end
-- The sewing room around the machine belongs to the tailor.
thrift.workshop = {id = "nadeloehr", name = "Nadelöhr", maker = "nadeloehr"}
function thrift.workshop.covers(x, z)
    return x > -0.95 and x < 4.5 and z < -11 and z > -16.4
end
venues[#venues + 1] = thrift

-- The corner door opens diagonally onto the crossing. The house behind it stays square to Nordwall.
local pharmacy = venue("lindwurm", "Lindwurm-Apotheke", "Nordwall · Ecke Marktgasse", 22.4, -175.15, 4.3, 135, 0, -0.1)
pharmacy.fixed, pharmacy.house = true, {x = 14, z = -176.75, yaw = 180}
venues[#venues + 1] = pharmacy

return venues
