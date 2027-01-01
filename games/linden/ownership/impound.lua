-- The yard of Hookline Recovery, where the police has cars towed to, and what it costs to get one back. Customers stand at
-- the counter, their cars along the fence on the right side of the house with the nose to the gate. Stored cars name a reason, so its id never changes.
local Sites = require("games.linden.klint.motors.sites")
local Impound = {id = "hookline", name = "Hookline Recovery", place = "1 Blackwater Boulevard", bays = {}, reasons = {}}

local site
for _, other in ipairs(Sites) do if other.kind == "recovery" then site = other end end

Impound.x, Impound.z = Sites.point(site, -7.21, site.front - 5.37)
for i = 1, 4 do
    local x, z = Sites.point(site, 32.8, -2 - i * 6)
    Impound.bays[i] = {x = x, z = z, yaw = site.yaw + math.rad(140)}
end

-- Fees are in cents.
for i, entry in ipairs({
    {"parken", "Falsch geparkt", 8000}, {"verkehr", "Verkehr behindert", 12000}, {"verlassen", "Verlassen abgestellt", 6000},
    {"unfall", "Unfallwagen", 10000}, {"flucht", "Fluchtfahrzeug", 25000}, {"beweis", "Beweismittel", 10000},
}) do
    local reason = {id = entry[1], name = entry[2], fee = entry[3]}
    Impound.reasons[i], Impound.reasons[reason.id] = reason, reason
end

return Impound
