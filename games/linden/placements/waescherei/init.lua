local Furniture = require("games.linden.placements.polizei.moebel")
local seating = require("games.linden.placements.seating")
local Sliding = require("games.linden.placements.schiebetueren")
local lights = require("games.linden.placements.waescherei.lights")
local public = require("games.linden.placements.waescherei.public")
local work = require("games.linden.placements.waescherei.work")

local function frontage(site, base)
    -- Anchor the window boxes and entrance tubs so the glazed entrance stays clear.
    local function mount(id, x, z, lift)
        site:place(id, {x = x, z = z, lift = base + lift}).fixed = true
    end
    mount("waescherei_schild", 0, .785, 3.05)
    mount("waescherei_wappen", 0, .385, 4.31)
    mount("waescherei_ausleger", -7.12, .28, 2.45)
    for _, s in ipairs({-1, 1}) do
        mount("waescherei_markise", s * 4.46, .225, 2.34)
        mount("shop_blumenkasten", s * 5.94, .675, .006)
        mount("shop_strandblumen", s * 5.94, .675, .476)
        mount("polizei_topf", s * 1.77, .97, .006)
        mount("polizei_hortensie", s * 1.77, .97, .538)
    end
end

-- Travel is along each leaf's local X. The two doors to the drying room slide apart.
local function doors(site, floor)
    local function panel(x, z, yaw, travel, label)
        Sliding.place(site, "waescherei_tuer", {x = x, z = z, yaw = yaw, lift = floor}, travel)
        local dx, dz = yaw == -90 and -.124 or 0, yaw == 0 and .124 or 0
        site:place("waescherei_schild_" .. label, {x = x + dx, z = z + dz, yaw = yaw, lift = floor + 2.57})
    end
    panel(-5.2, -6.4, 0, -1.30, "buero")
    panel(-1.9, -6.4, 0, -1.30, "wc")
    panel(.79, -6.4, 0, -1.30, "trocknen")
    panel(2.96, -6.4, 0, 1.30, "trocknen")
    panel(1.85, -3.82, -90, -1.30, "waschen")
    site:place("waescherei_schild_waschen", {x = 2.96, z = -6.524, yaw = 180, lift = floor + 2.57})
end

return function(objects, origin)
    local site = objects:group(origin)
    local base = origin.lift or 0
    local floor = base + .018
    local function put(id, x, z, yaw, lift)
        return site:place(id, {x = x, z = z, yaw = yaw, lift = floor + (lift or 0)})
    end
    Furniture.register(objects)
    seating(objects, {"kneipe_barhocker", "kneipe_polsterbank"})
    if not objects.library.waescherei_ausbau then objects:define("waescherei_ausbau", {range = 90}) end
    site:place("waescherei_haus", {lift = base})
    site:place("waescherei_ausbau", {lift = base})
    frontage(site, base)
    doors(site, floor)
    public(put)
    work(put)
    return lights(put)
end
