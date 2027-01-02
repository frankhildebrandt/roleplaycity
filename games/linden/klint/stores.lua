-- The thresholds face south. Keep the order append-only for persistent door IDs.
local function store(id, name, description, x, z, color, ink, mark, light)
    return {
        id=id, name=name, description=description, origin={x=x, z=z, yaw=0},
        x=x, z=z+2.2, yaw=0, color=color, ink=ink, mark=mark, light=light,
    }
end

local stores = {
    store("klintrook", "Rook Market", "24/7 · Lebensmittel und Getränke", 341,11773, 0x16433e, 0xffc15e, "rook", 0xfff1cf),
    store("klintmorrow", "Morrow's", "Restaurant am Ravenmere Park", 379,11773, 0x52292a, 0xf2cc91, "fork", 0xffb974),
    store("klintcutler", "Cutler & Pike", "Bekleidung und Anprobe", 437,11773, 0x20262b, 0xd4b583, "lapel", 0xffdbac),
}
local function clothier(site)
    site.service = "shop"
    function site.sales(x, z)
        return math.abs(x) < 7 and z < -0.35 and z > -12
    end
    return site
end
clothier(stores[3])

local function branch(id, district, offer, x, z, till, stock)
    local rook = stores[1]
    local site = store(id, rook.name.." · "..district, "24/7 · "..offer, x,z,
        rook.color, rook.ink, rook.mark, rook.light)
    site.brand, site.till, site.stock = rook.name, till, stock
    stores[#stores+1] = site
end

branch("rookslate", "Slate Row", "Brot und Frühstück", -101,11773, -3,
    {"bread","pastry","coffee","water"})
branch("rookmist", "Mist Wharf", "Reiseproviant, Rucksäcke und Koffer", 571,11677, 3,
    {"apple","water","bread","pack","sports","suitcase"})
branch("rookpress", "Press Lane", "Pizza zum Mitnehmen", 187,12061, -3,
    {"moewenrot","deichgruen","beer","water"})
branch("rookcrown", "Crown Point", "Kaffee, Gebäck und Obst", 475,12349, 3,
    {"coffee","pastry","apple","water"})
branch("rookash", "Ashbank", "Frisches Obst und Küsteneintopf", 917,11869, -3,
    {"apple","stew","bread","water"})
branch("rookspindle", "Spindle Yard", "Getränke und Abendbrot", 1013,12253, 3,
    {"water","beer","spirit","bread"})

local outfitter = store("klintvane", "Thornvane", "Ausrüster · Werkzeug, Sport und Waffen", 283,11773,
    0x5f4a1e, 0xf1e2b8, "vane", 0xffe2b4)
outfitter.stock = {"knife","bat","crowbar","pistol","pack","holster","ziptie","rope"}
stores[#stores+1] = outfitter

-- The fascia carries the word mark in its own spelling and a plain face.
local function label(brand, site)
    site.brand, site.sans = brand, true
    stores[#stores+1] = clothier(site)
end

label("STOOPLINE", store("klintstoop", "Stoopline", "Streetwear, Club und Retro in Slate Row",
    -136,11869, 0x2b2f36, 0xf15a29, "stoop", 0xffd9b0))
label("offgrain", store("klintoffgrain", "Offgrain", "Avantgarde, Sport und Arbeitskleidung in Spindle Yard",
    1016,12061, 0xe7e6e1, 0x141414, "grain", 0xfff4e4))

return stores
