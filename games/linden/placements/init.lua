local neighbours = require("games.linden.placements.neighbours")
local base = require("games.linden.placements.base")
local venues = require("games.linden.placements.venues")
local adverts = require("games.linden.placements.baudi.reklame")
local stories = require("games.linden.places.stories.build")
local marsh = require("games.linden.places.marsh.build")

return function(plan, library)
    local objects = base(library)
    venues(objects)
    adverts(objects)
    neighbours(objects)
    stories(objects)
    require("games.linden.places.fishery.build")(objects)
    marsh(objects)
    require("games.linden.places.asphalt.install")(objects)
    require("games.linden.places.woodland.build")(objects)
    require("games.linden.placements.klint")(objects)
    objects.editable = {}
    for i, point in ipairs(plan) do
        local item = objects:place(point.id, point)
        item.index = i
        objects.editable[i] = item
    end
    return objects
end
