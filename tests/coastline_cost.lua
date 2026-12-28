local Coastline = require("games.linden.scenery.buildings.coastline")
local Kit = require("games.linden.scenery.buildings.kit")
local Homes = require("games.linden.scenery.buildings.homes")
local Stage = require("tests.coastline_scene")

-- Measure only native geometry construction, before upload, with the same four sites on each pass.
local function measure(name, draw, list)
    for detail = 0, 3 do
        local times, triangles = {}
        for i = 1, 81 do
            local g = Geometry.new()
            local start = clock.now()
            for _, b in ipairs(list) do draw(Kit.new(g, b, detail), b) end
            if i > 10 then times[#times+1] = (clock.now()-start)*1e3 end
            if triangles then assert(g:triangles() == triangles) end
            triangles = g:triangles()
            collectgarbage("step", 16)
        end
        table.sort(times)
        print(("%-9s LOD %d   %5d tris   median %.3f ms   p95 %.3f ms"):format(
            name, detail, triangles, times[36], times[68]))
    end
end

local detached = {}
for i, b in ipairs(Stage.shops) do
    local site = {}
    for key, value in pairs(b) do site[key] = value end
    site.joinLeft, site.joinRight = nil, nil
    site.x = site.x+(i-2.5)*1.8
    detached[i] = site
end
measure("detached", Coastline.shop, detached)
measure("frontage", Coastline.shop, Stage.shops)
measure("captain", Coastline.home, Stage.homes)
measure("cottage", Homes.cottage, Stage.homes)
