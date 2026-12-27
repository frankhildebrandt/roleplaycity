-- The pen and bottles rest on the steel worktop, separately from the movable stools.
local function supplies(site, floor, x, z, yaw)
    local angle, top = math.rad(yaw), floor + .902
    site:place("tattoo_schrank", {x = x, z = z, lift = floor, yaw = yaw})
    for _, piece in ipairs({{"tattoo_farben", -.14}, {"tattoo_stift", .073}}) do
        site:place(piece[1], {x = x + math.sin(angle)*piece[2], z = z + math.cos(angle)*piece[2],
                              lift = top, yaw = yaw})
    end
end

local function wash(site, floor, side, w)
    local x = (w - .35) * -side
    site:place("krankenhaus_waschplatz", {x = x, z = -8.97, yaw = 90*side, lift = floor})
    site:place("krankenhaus_spender", {x = (w - .004) * -side, z = -8.12, yaw = 90*side, lift = floor + 1.46})
    site:place("friseur_wandbord", {x = (w - .004) * -side, z = -8.97, yaw = 90*side, lift = floor + 1.8})
    for i, id in ipairs({"friseur_tuecher", "tattoo_farben", "friseur_tuecher"}) do
        site:place(id, {x = (w - .183) * -side, z = -8.97 + (i-2)*.503, yaw = 90*side, lift = floor + 2.049})
    end
end

return function(site, design, floor, lamp)
    local side, w = design.side, design.halfWidth
    local function station(x, z, yaw, lightSide)
        site:place("tattoo_stuhl_" .. design.id, {x = x, z = z, lift = floor, yaw = yaw})
        local item = site:place("tattoo_leuchte", {x = x + lightSide*1.08, z = z - .19,
                                                yaw = -90*lightSide, lift = floor})
        lamp(item, 1.82, .8, 2.65, 0xfff5e1, .77)
    end
    if design.id == "stich" then
        station(-2.95, -6.82, 16, -1)
        station(-.19, -7.51, -14, 1)
        supplies(site, floor, -1.45, -6.68, 0)
        site:place("krankenhaus_hocker", {x = -1.38, z = -7.65, lift = floor, yaw = -90})
    else
        station(1.94, -6.98, -23, 1)
        supplies(site, floor, .32, -7.9, 23)
        site:place("krankenhaus_hocker", {x = .33, z = -6.48, lift = floor, yaw = 90})
        site:place("krankenhaus_gruenpflanze", {x = 4.37, z = -4.7, lift = floor})
    end
    wash(site, floor, side, w)
    site:place("tattoo_motive_" .. design.id, {x = -side*(w-3.42), z = -10.098, lift = floor + 1.24})
    site:place("krankenhaus_gruenpflanze", {x = side*(w-.78), z = -6.16, lift = floor})
end
