-- Feed the illustrated street map from the same curves used by the game.
package.path = "./?.lua;./?/init.lua"
local atlas = require("games.linden.island.atlas")

local function path(kind, name, points)
    local columns = {kind, name}
    for _, point in ipairs(points) do
        columns[#columns + 1] = point.x
        columns[#columns + 1] = point.z
    end
    print(table.concat(columns, "\t"))
end

path("coast", atlas.name, atlas.coast)
for _, lake in ipairs(atlas.lakes) do path("lake", "", lake) end
for _, road in ipairs(atlas.roads) do path("road", road.kind, road.points) end
for _, stop in ipairs(atlas.stops) do path("stop", stop.id, {stop})
    print("label", stop.id, stop.name) end
for _, site in ipairs(atlas.venues) do path("venue", site.id, {site.origin}) end
for _, house in ipairs(require("games.linden.island.buildings")) do
    if math.abs(house.x) < 280 and math.abs(house.z) < 240 then
        path("house", house.kind, {house, {x = house.w, z = house.d}})
    end
end
