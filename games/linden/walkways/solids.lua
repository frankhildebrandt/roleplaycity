local Plan = require("games.linden.walkways.plan")
local structure = require("games.linden.walkways.structure")

-- Slice sloping guards so they clear a walker passing underneath the upper flight.
local function solids(site)
    local result = {}
    structure(site, function(kind, u, y, v, w, h, d, climb)
        local count = climb and site.steps or 1
        local height = h + (climb or 0)/count
        local step = (kind == "step" or kind == "landing" or kind == "deck") and 0.34
        for i = 1, count do
            local t = (i - 0.5)/count - 0.5
            local x, z = Plan.point(site, u, v + t*d)
            result[#result + 1] = {
                x = x, y = y + t*(climb or 0) - height/2, z = z,
                w = w, h = height, d = d/count, volume = true, step = step,
                crossing = kind == "sill" or kind == "ladder",
            }
        end
    end)
    return result
end

-- The tile containing the middle draws the whole span. Neighbour tiles share the boxes at seams.
return function(cell)
    for _, site in ipairs(Plan.sites) do
        local dx = site.x - cell.x
        local dz = site.z - site.facing*site.length/2 - cell.z
        if math.abs(dx) < 24 + site.half + 2.2 and math.abs(dz) < 25 + site.length/2 then
            if dx >= -24 and dx < 24 and dz >= -24 and dz < 24 then cell.walkway = site end
            site.solids = site.solids or solids(site)
            for _, box in ipairs(site.solids) do
                if math.abs(box.x - cell.x) <= 24 + box.w/2 and math.abs(box.z - cell.z) <= 24 + box.d/2 then
                    cell.solids[#cell.solids + 1] = box
                end
            end
        end
    end
end
