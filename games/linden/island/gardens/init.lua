local Buckets = require("engine.world.buckets")
local plan = require("games.linden.island.gardens.plan").new()
local Gardens = {sites = plan}
local tiles, solids, doors, plots = Buckets.new(48), Buckets.new(48), Buckets.new(48), Buckets.new(16)
local abs = math.abs

require("games.linden.island.gardens.town")(plan)
require("games.linden.island.gardens.coast")(plan)
require("games.linden.island.gardens.country")(plan)
require("games.linden.island.gardens.edges")(plan)
require("games.linden.island.gardens.yards")(plan)

-- One tile draws the entire site. Every tile a wall reaches must also see its collider.
for _, site in ipairs(plan) do
    local x, z = site.x+24, site.z+24
    tiles:add(site, x, z, x, z)
    for _, box in ipairs(site.solids) do
        local u, v = box.x+24, box.z+24
        solids:add(box, u-box.w/2, v-box.d/2, u+box.w/2, v+box.d/2)
    end
    for _, door in ipairs(site.doors or {}) do doors:add(door, door.x+24, door.z+24, door.x+24, door.z+24) end
    local p = site.plot
    local w, d = p.w/2 + 6, p.d/2 + 6
    plots:add(p, p.x-w, p.z-d, p.x+w, p.z+d)
end

-- Reserve even the parts without a collider, especially gate openings and parking bays.
function Gardens.clear(x, z, radius)
    local nearby = plots:at(x, z)
    if nearby then
        for _, p in ipairs(nearby) do
            if abs(x-p.x) < p.w/2 + radius and abs(z-p.z) < p.d/2 + radius then return false end
        end
    end
    return true
end

-- The doors of the garages for rent are replicated switches.
function Gardens.populate(cell)
    cell.gardens = tiles:at(cell.x, cell.z)
    local list, switches = solids:at(cell.x, cell.z), doors:at(cell.x, cell.z)
    if list then
        for _, box in ipairs(list) do cell.solids[#cell.solids+1] = box end
    end
    if switches then
        cell.switches = cell.switches or {}
        for _, door in ipairs(switches) do cell.switches[#cell.switches+1] = door end
    end
end

return Gardens
