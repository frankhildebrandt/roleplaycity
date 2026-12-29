local Ranks = require("games.linden.duty.ranks")
local Permissions = require("engine.permissions")
local Clearance = {x=66.5, desk=13076.7, mark=13078.15, lane=59.85, gate=13073}

function Clearance.staff(player)
    return Ranks.department(player.state.duty)==1 or Permissions.allows(player,"airportDoors")
end

function Clearance.allowed(world,player,door)
    if door.access=="station" then
        return Clearance.staff(player) or player.cleared and world.roster and Ranks.department(world.roster:rank(player))==1
    end
    if door.access=="staff" then return Clearance.staff(player) end
    if door.access=="apron" and player.z>door.z then return true end
    return player.cleared or Clearance.staff(player)
end

function Clearance.operator(p)
    return math.abs(p.x-Clearance.x) <= 1.65 and p.z < Clearance.desk-0.65 and p.z > Clearance.desk-2.4
end

function Clearance.waiting(p)
    return math.abs(p.x-Clearance.x) <= 0.75 and math.abs(p.z-Clearance.mark) <= 0.64
end

-- A shared open door is never proof that this particular traveller was admitted.
function Clearance.blocked(world,player,dx,dz,radius)
    local gates=world.objects.airportGates
    if not gates or player.z<13054 or player.z>13106 then return false end
    for _,door in ipairs(gates) do
        local x,z=player.x-door.x,player.z-door.z
        local u,v=x*door.cos-z*door.sin,x*door.sin+z*door.cos
        local step=dx*door.sin+dz*door.cos
        if math.abs(u)<door.w/2+radius and v*step<0
            and math.abs(v)-math.abs(step)<radius+door.d/2 and not Clearance.allowed(world,player,door) then
            return true
        end
    end
    return false
end

local function notice(world, player, text)
    if world.exchange then world.exchange.send(player.id, "arrival "..text) end
end

-- Only one standing passenger fits the decision. Never pick a player by iteration order.
function Clearance.grant(world, officer, players)
    if not Clearance.operator(officer) or not Permissions.allows(officer,"airportDoors") then
        if officer.state.sitting then return nil end
        return false
    end
    local guest
    for _,p in pairs(players) do
        if not p.flight and Clearance.waiting(p) then
            if guest then
                notice(world,officer,"Bitte nur eine Person auf die Markierung stellen")
                return false
            end
            guest = p
        end
    end
    if not guest or guest.cleared then return nil end
    if not guest.created or guest.state.sitting or guest.state.ragdoll or guest.state.lift then
        notice(world,officer,"Eine Person muss auf der Markierung stehen")
        return false
    end
    guest.cleared = true
    local profiles = world.exchange and world.exchange.sim.profiles
    if profiles and not profiles:save(guest) then
        guest.cleared = nil
        notice(world,officer,"Freigabe konnte nicht gespeichert werden")
        return false
    end
    notice(world,officer,"Freigegeben · "..guest.characterName)
    notice(world,guest,"Einreise erlaubt · Du kannst jetzt durch Security gehen")
    return true
end

return Clearance
