local base = require("games.linden.placements.base")
local venues = require("games.linden.placements.venues")

return function(plan, library)
    local objects = base(library)
    venues(objects)
    objects.editable = {}
    for i, point in ipairs(plan) do
        local item = objects:place(point.id, point)
        item.index = i
        objects.editable[i] = item
    end
    return objects
end
