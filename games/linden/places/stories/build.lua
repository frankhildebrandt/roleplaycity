local Buckets = require("engine.world.buckets")
local Lamps = require("games.linden.placements.lamps")
local targets = require("games.linden.places.stories")
local plans = require("games.linden.places.stories.sites")
local builders = {
    bogen = require("games.linden.places.stories.panorama"),
    glutbucht = require("games.linden.places.stories.camp"),
    wurzel = require("games.linden.places.stories.commune"),
    faerberei = require("games.linden.places.stories.dyehouse"),
    schrott = require("games.linden.places.stories.salvage"),
}

-- Reserve the spaces between props as well as their individual footprints.
local function build(objects, target, make)
    local p, lamps = plans[target.id], {}
    local function light(item, x, y, z, radius, color, power)
        lamps[#lamps+1] = {
            x = item.x + x*item.c + z*item.s, y = item.y + y*item.scale, z = item.z - x*item.s + z*item.c,
            radius = radius, color = color, power = power, fire = item.shape.id == "story_feuer",
        }
    end
    local first = #objects.all + 1
    make(objects, p, light)
    for i = first, #objects.all do objects.all[i].fixed = true end
    local site = {target = target, x = p.x, z = p.z, rx = p.rx, rz = p.rz, lights = Lamps.all(lamps)}
    local left, top, right, bottom = p.x-p.rx, p.z-p.rz, p.x+p.rx, p.z+p.rz
    objects.footprints:add(site, left-8, top-8, right+8, bottom+8)
    local half = objects.size/2
    objects.storyCells:add(site, left+half, top+half, right+half, bottom+half)
end

return function(objects)
    objects.storyCells = Buckets.new(objects.size)
    for _, model in ipairs({"story_stamm", "story_bogenbank"}) do
        local bench = objects.library[model] or objects:define(model, {})
        bench.seats = {{x = -.51}, {x = .51}}
    end
    for _, target in ipairs(targets) do
        build(objects, target, builders[target.id])
    end
end
