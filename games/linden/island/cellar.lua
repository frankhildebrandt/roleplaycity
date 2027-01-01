local Studio = require("games.linden.klint.salons.cellar")
local Ramp = require("games.linden.klint.kcpd.ramp")
local Quays = require("games.linden.klint.quays")
local origin = require("games.linden.island.atlas").targets.pizzeria.origin
local homes
local Cellar = {left = -6, right = 4, back = -13.92, front = -5, pitch = -2.7}

-- Glutmöwe faces west. Lower only the ground mesh and sight lines under its solid floor.
-- Leave room for the two-metre grid to slope back up under the surrounding rooms.
function Cellar.bed(x, z, height)
    local bed = Studio.bed(x,z)
    if bed then return bed end
    if Ramp.excavated(x,z) then return Ramp.base - 1 end
    homes = homes or require("games.linden.klint.homes.bed")
    bed = homes(x,z)
    if bed then return math.min(bed,height) end
    bed = z > 10000 and Quays.bed(x,z,height)
    if bed then return bed end
    local u, v = z - origin.z, origin.x - x
    if u >= Cellar.left and u <= Cellar.right and v >= Cellar.back and v <= Cellar.front then
        return 2 * Cellar.pitch - 0.6
    end
    return height
end

return Cellar
