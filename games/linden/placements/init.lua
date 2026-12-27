local Objects = require("engine.world.objects")
local Terrain = require("games.linden.island.terrain")
local catalog = require("games.linden.placements.catalog")
local cafe = require("games.linden.placements.cafe")
local lakeside = require("games.linden.placements.silbersee")

return function(plan, library)
    local objects = Objects.new(48, Terrain.height)
    if library then objects.library = library else catalog(objects) end
    cafe(objects)
    lakeside(objects)
    objects.editable = {}
    for i, point in ipairs(plan) do
        local item = objects:place(point.id, point)
        item.index = i
        objects.editable[i] = item
    end
    return objects
end
