local Objects = require("engine.world.objects")
local Terrain = require("games.linden.island.terrain")
local catalog = require("games.linden.placements.catalog")
local cafe = require("games.linden.placements.cafe")
local lakeside = require("games.linden.placements.silbersee")

-- Standalone building demos use the same landmarks and their own model library.
return function(library)
    local objects = Objects.new(48, Terrain.height)
    if library then objects.library = library else catalog(objects) end
    cafe(objects)
    lakeside(objects)
    return objects
end
