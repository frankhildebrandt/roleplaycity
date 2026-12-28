local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local Terminals = {}

-- The client mesh and the bank service point share the same world-space cabinet.
local function add(id, offset)
    local site = Atlas.targets[id]
    local origin = site.origin or {x = 0, z = 0}
    local x, z = origin.x + offset, origin.z + .76
    Terminals[#Terminals + 1] = {
        x = x, y = Terrain.height(x, z), z = z, w = .96, h = 2.12, d = .76, volume = true,
        destination = id, offset = offset,
    }
end

add("kai", -2.1)
add("kneipe", 1.94)
add("motel", -4.25)
add("fundstueck", 2.12)
add("baudi", -6.64)

function Terminals.populate(cell)
    for _, box in ipairs(Terminals) do
        if math.abs(cell.x - box.x) < 24 and math.abs(cell.z - box.z) < 24 then
            cell.terminal = box
            cell.solids[#cell.solids + 1] = box
        end
    end
end

return Terminals
