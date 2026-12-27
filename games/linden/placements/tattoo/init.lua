local Studios = require("games.linden.tattoos.studios")
local Rooms = require("games.linden.placements.tattoo.rooms")
local work = require("games.linden.placements.tattoo.work")

-- Define seats before placing a single instance, including in an independent workshop library.
local function seats(objects, design)
    local function add(id, points)
        local model = objects.library[id] or objects:define(id, {})
        model.seats = model.seats or points
    end
    add("tattoo_stuhl_" .. design.id, {{z = .06}})
    add("polizei_wc", {{z = .116}})
    add("krankenhaus_hocker", {{}})
    if design.id == "stich" then
        add("kneipe_polsterbank", {{x = -.47, z = .073}, {x = .47, z = .073}})
    else
        add("motel_sessel", {{z = .045}})
    end
end

local function frontage(site, design, base, lamp)
    local dock, w = design.id == "stich", design.halfWidth
    site:place("tattoo_haus_" .. design.id, {lift = base})
    site:place("tattoo_schild_" .. design.id, {z = dock and .042 or .004, lift = base + 2.86})
    site:place("tattoo_ausleger_" .. design.id, {x = (w+.08)*design.side, z = .118, lift = base + 2.26})
    for _, side in ipairs({-1, 1}) do
        if dock then
            site:place("kneipe_pflanzfass", {x = side*4.86, z = .73, lift = base})
            site:place("kneipe_strandhafer", {x = side*4.86, z = .73, lift = base + .51})
        else
            site:place("tattoo_markise", {x = side*3.33, z = .005, lift = base + 2.382})
            site:place("motel_kuebel", {x = side*4.38, z = .73, lift = base})
            site:place("motel_strandrose", {x = side*4.38, z = .73, lift = base + .455})
        end
        local id = dock and "kneipe_wandlaterne" or "motel_wandleuchte"
        lamp(site:place(id, {x = side*1.54, z = .004, lift = base + 2.09}), .28, .74, 4.5, 0xffc073, .72)
    end
end

local function ceiling(site, design, base, lamp)
    local dock, s = design.id == "stich", design.side
    local function pendant(x, z)
        local id = dock and "kneipe_haengelampe" or "friseur_leuchte"
        local item = site:place(id, {x = x, z = z, lift = base + (dock and 3.48 or 2.66)})
        lamp(item, dock and -.88 or -.045, 0, 5.3, 0xffdfae, .66)
    end
    for _, side in ipairs({-1, 1}) do pendant(3.21*side, -2.36) end
    if not dock then pendant(-.74, -5.27) end
    local function flush(x)
        lamp(site:place("mode_haus_raumlicht", {x = x, z = -8.55, lift = base + 3.38}),
             -.09, 0, 4.8, 0xffecc8, .65)
    end
    flush(-s*(design.halfWidth-3.42))
    flush(s*(design.halfWidth-1.88))
end

-- Compute the point-light positions from the actual fixtures, including rotated lamp arms.
local function studio(design)
    return function(objects, origin)
        local lights, site = {}, objects:group(origin)
        local base = origin.lift or 0
        local floor = base + .012
        local function lamp(item, dy, dz, range, colour, power)
            lights[#lights + 1] = {item.x + item.s*dz, item.y + dy, item.z + item.c*dz, range, colour, power}
        end
        seats(objects, design)
        frontage(site, design, base, lamp)
        Rooms.reception(site, design, floor)
        Rooms.waiting(site, design, floor)
        Rooms.wc(site, design, floor)
        work(site, design, floor, lamp)
        ceiling(site, design, base, lamp)
        return function(renderer)
            for _, light in ipairs(lights) do renderer:light(unpack(light)) end
        end
    end
end

return {stich = studio(Studios[1]), mohn = studio(Studios[2])}
