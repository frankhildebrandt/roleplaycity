local Atlas = require("games.linden.island.atlas")
local Objects = require("engine.world.objects")
local Lamps = require("games.linden.placements.lamps")
local autohaus = require("games.linden.placements.autohaus")
local clinic = require("games.linden.placements.krankenhaus")
local shop = require("games.linden.placements.shop")
local station = require("games.linden.placements.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local boutique = require("games.linden.placements.mode.haus")
local fittings = require("games.linden.placements.mode.salon")

local function police(variant)
    return function(objects, origin)
        local first = #objects.all + 1
        station(objects, variant, origin)
        return Lamps.station(objects, first)
    end
end

local tattoo = require("games.linden.placements.tattoo")
local homes = require("games.linden.placements.eigenheim")
local row = require("games.linden.placements.lotsenreihe")
local builders = {
    zweitfaden = require("games.linden.placements.zweitfaden"),
    lindwurm = require("games.linden.placements.lindwurm"),
    deichhaus = homes.deichhaus, kuestenvilla = homes.kuestenvilla,
    lotsenreihe = row.lotsenreihe, zwillingshaus = row.zwillingshaus,
    moewenhof = require("games.linden.placements.moewenhof"),
    gaengeviertel = require("games.linden.placements.gaengeviertel"),
    speicher = require("games.linden.placements.speicher"),
    lichtflut = require("games.linden.placements.lichtflut"),
    stich = tattoo.stich, mohn = tattoo.mohn,
    friseur = require("games.linden.placements.friseur"),
    baudi = require("games.linden.placements.baudi"),
    kneipe = require("games.linden.placements.kneipe"),
    motel = require("games.linden.placements.motel"),
    restaurant = require("games.linden.placements.restaurant"),
    waescherei = require("games.linden.placements.waescherei"),
    pizzeria = require("games.linden.placements.pizzeria"),
    stadt = police("stadt"), land = police("land"), posten = police("posten"),
}

function builders.shopfront(objects, origin, style)
    local lights = boutique(objects, origin, style)
    fittings(objects, origin, style)
    return lights
end

function builders.autohaus(objects, origin)
    local first = #objects.all + 1
    autohaus(objects, origin)
    return Lamps.showroom(objects, first)
end

function builders.krankenhaus(objects, origin)
    local _, lights = clinic(objects, origin)
    return lights
end

function builders.shop(objects, origin)
    objects:group(origin):place("bank", {x = 3.08, z = 1.04})
    return Lamps.shop(shop(objects, origin))
end

-- Keep the footprint of each complete ensemble, including canopies and motel rooms.
local function bounds(items, first)
    local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
    for i = first, #items do
        local item = items[i]
        local box = Objects.volume(item, item.shape.bounds)
        left, top = math.min(left, box.x - box.rx), math.min(top, box.z - box.rz)
        right, bottom = math.max(right, box.x + box.rx), math.max(bottom, box.z + box.rz)
    end
    return {x = (left + right) / 2, z = (top + bottom) / 2, rx = (right - left) / 2, rz = (bottom - top) / 2}
end

return function(objects)
    objects.venues = {}
    Doors.enable(objects, Atlas.extent)
    for _, target in ipairs(Atlas.venues) do
        local first = #objects.all + 1
        local build = target.style and builders.shopfront or builders[target.id]
        local lights = build(objects, target.origin, target.style)
        if target.fixed then
            for i = first, #objects.all do objects.all[i].fixed = true end
        end
        local site = bounds(objects.all, first)
        site.target, site.lights = target, lights
        objects.venues[#objects.venues + 1] = site
    end
end
