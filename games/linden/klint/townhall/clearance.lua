local Permissions = require("engine.permissions")
local Site = require("games.linden.klint.townhall.site")
local Clearance = {}

-- The server team opens the upper floor. Whoever it takes along walks through the open door.
function Clearance.staff(player)
    return Permissions.allows(player,"airportDoors")
end

-- Note once per step whether anybody online could open the upper floor.
function Clearance.watch(world,players)
    world.townhallStaffed = false
    for _,player in pairs(players) do
        if Clearance.staff(player) then world.townhallStaffed = true return end
    end
end

-- Without anybody to ask, the way out opens for everyone who is still inside. The way in never does.
function Clearance.allowed(world,player)
    return Clearance.staff(player)
        or not world.townhallStaffed and Site.internal(player.state.floor or 0,player.x,player.z)
end

return Clearance
