local Permissions = require("engine.permissions")
local Site = require("games.linden.klint.hospital.site")
local Clearance = {}

-- Clinic jobs whose rank may open doors pass on and off duty, and so does the server team.
function Clearance.staff(player)
    local rank = player.rank
    return rank~=nil and rank.job.base==2 and rank:may("doors") or Permissions.allows(player,"airportDoors")
end

-- Note once per step whether anybody online could open the staff storey.
function Clearance.watch(world,players)
    world.clinicStaffed = false
    for _,player in pairs(players) do
        if Clearance.staff(player) then world.clinicStaffed = true return end
    end
end

-- Without anybody to ask, the way out opens for everyone who is still inside. The way in never does.
function Clearance.allowed(world,player)
    return Clearance.staff(player)
        or not world.clinicStaffed and Site.internal(player.state.floor or 0,player.x,player.z)
end

return Clearance
