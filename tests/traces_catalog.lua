-- Regenerate the catalogue from the public IDs, geometry and first real placement of each model.
package.path = "./?.lua;./?/init.lua;" .. package.path
local Traces = require("games.linden.scenery.traces")
local Probe = require("tests.traces_probe")
local ids, first = {}, {}
for id in pairs(Traces.catalog) do ids[#ids+1] = id end
for _, site in ipairs(Traces.sites) do first[site.id] = first[site.id] or site end
table.sort(ids, function(a,b)
    local x, y = Traces.catalog[a].group, Traces.catalog[b].group
    if x == y then return a < b end
    return x < y
end)

local function bounds(low, high)
    local left, right = math.floor(low*1000+1e-8), math.ceil(high*1000-1e-8)
    return left .. "…" .. right
end

local function position(p)
    return ("%.2f / %.2f"):format(p.x,p.z):gsub("%.",",")
end

local last
for _, id in ipairs(ids) do
    local model = Traces.catalog[id]
    local site = assert(first[id], "Unplaced trace " .. id)
    if last ~= model.group then
        local path = "../games/linden/scenery/traces/models/" .. model.module .. ".lua"
        print(("\n### [%s](%s) · %s\n"):format(model.group, path, model.wall and "Wand" or "Auflage"))
        print("| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |")
        print("|---|---:|---:|---:|---:|---|---:|")
        last = model.group
    end
    local p = Probe.model(model.draw)
    print(("| `%s` | %s | %s | %s | %d | %s | %s |"):format(id, bounds(p.left,p.right),
          bounds(p.bottom,p.top), bounds(p.back,p.front), p.triangles, site.name, position(site)))
end
