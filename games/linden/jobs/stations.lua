-- The buildings of the police (1), the clinic (2) and the workshop (3).
local Atlas = require("games.linden.island.atlas")
local Police = require("games.linden.klint.kcpd.site")
local Clinic = require("games.linden.klint.hospital.site")
local shop = require("games.linden.klint.motors.sites")[6]
local Stations = {}

local function around(target, reach)
    local origin = Atlas.targets[target].origin
    return function(x, z) return math.abs(x - origin.x) < reach and math.abs(z - origin.z) < reach end
end

local buildings = {
    {base = 1, inside = Police.inside}, {base = 1, inside = around("stadt", 14)},
    {base = 2, inside = Clinic.inside}, {base = 2, inside = around("krankenhaus", 16)},
    {base = 3, inside = function(x, z) return math.abs(x - shop.x) < 24 and z < shop.z + 1 and z > shop.z - shop.depth - 1 end},
}

-- The station whose building stands here, if any.
function Stations.at(x, z)
    for _, building in ipairs(buildings) do if building.inside(x, z) then return building.base end end
end

return Stations
