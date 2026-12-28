local Buckets = require("engine.world.buckets")
local Kit = require("games.linden.scenery.traces.kit")
local plan = require("games.linden.scenery.traces.plan").new()
local tiles = Buckets.new(48)
local Traces = {sites = plan, catalog = require("games.linden.scenery.traces.catalog")}

local districts = {
    "quay", "town", "yards", "gardens", "repair", "docks", "coast", "night",
    "courts", "ferry", "fronts",
}
for _, district in ipairs(districts) do
    require("games.linden.scenery.traces.places." .. district)(plan)
end

-- A building can cross a cell edge. Its props must change LOD together with their support.
for _, site in ipairs(plan) do
    local owner = site.host or site
    tiles:add(site, owner.x+24, owner.z+24, owner.x+24, owner.z+24)
end

function Traces.draw(g, cell, detail)
    if detail ~= 0 then return end
    local sites = tiles:at(cell.x, cell.z)
    if not sites then return end
    for _, site in ipairs(sites) do site.draw(Kit.new(g, cell, site)) end
end

return Traces
