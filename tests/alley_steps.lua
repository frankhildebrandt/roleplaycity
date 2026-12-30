local Alleys = require("games.linden.island.alleys")
local doors = require("games.linden.island.alleys.doors")
local height = require("games.linden.island.terrain").sampler(true)
local Buildings = require("games.linden.scenery.buildings")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local abs = math.abs
local function ignore() end
local mesh = {triangle = ignore, tube = ignore, hem = ignore, flag = ignore, vertexCount = function() return 0 end}

-- Check the actual near-model thresholds, including the downhill edge of each stone.
local function checkPaving(x, y, z, w, h, d)
    for i = -1, 1 do
        for j = -1, 1 do
            local u, v = x+i*w/2, z+j*d/2
            local paving = height(u,v)+0.006
            if not Alleys.near(u,v) or paving < y-h/2 or paving >= y+h/2 then
                error(("Floating, buried or unpaved step at %.3f, %.3f"):format(u,v))
            end
        end
    end
end

function mesh:box(x, y, z, w, h, d, color)
    if color ~= Joinery.stone or math.max(w,d) < 1 or y-h/2 > self.site.y then return end
    for _, door in ipairs(self.doors) do
        local dx, dz = x-door.x, z-door.z
        if abs(dx*door.dz-dz*door.dx) < 0.001 and dx*dx+dz*dz < 0.25 then
            assert(not door.found, "Duplicate step")
            door.found = true
            checkPaving(x, y, z, w, h, d)
        end
    end
end

local sites, count = {}, 0
doors(function(door)
    local site = door.building
    if site.kind ~= "terrace" and site.kind ~= "captain" and site.kind ~= "frontage" then return end
    if site.style == "warehouse" and not door.rear and not site.name then return end
    local list = sites[site] or {}
    list[#list+1], sites[site] = door, list
end)

for site, list in pairs(sites) do
    mesh.site, mesh.doors = site, list
    Buildings.draw(mesh, site, 0)
    for _, door in ipairs(list) do
        assert(door.found, ("Missing step at %.2f, %.2f"):format(door.x,door.z))
        count = count+1
    end
end
print(("Checked %d modelled doorsteps"):format(count))
