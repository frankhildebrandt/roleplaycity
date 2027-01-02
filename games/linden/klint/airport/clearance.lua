local Shift = require("games.linden.jobs.shift")
local Permissions = require("engine.permissions")
local Clinic = require("games.linden.klint.hospital.clearance")
local Townhall = require("games.linden.klint.townhall.clearance")
local Clearance = {x=66.5, desk=13076.7, mark=13078.15, lane=59.85, gate=13073, detector=13075.65}

-- The Discord role alone decides, also for passengers admitted at the counter.
function Clearance.listed(player)
    return Permissions.allows(player,"leaveAirport")
end

-- Police on duty whose rank may open doors.
local function officer(player)
    return Shift.base(player)==1 and Shift.may(player,"doors")
end

function Clearance.staff(player)
    return Permissions.allows(player,"airportDoors") or Clearance.listed(player) and officer(player)
end

local function inside(door)
    return door.x>48 and door.x<120 and door.z>13053 and door.z<13107
end

-- Interlocks open for the team, custody doors also for police on duty. Only the airport asks officers for a whitelist.
function Clearance.escort(player,door)
    if Permissions.allows(player,"airportDoors") then return true end
    if not door.custody then return false end
    return Clearance.staff(player) or not inside(door) and officer(player)
end

function Clearance.allowed(world,player,door)
    if door.access=="station" then
        return Clearance.staff(player)
            or Clearance.listed(player) and player.rank~=nil and player.rank.job.base==1 and player.rank:may("doors")
    end
    if door.access=="clinic" then return Clinic.allowed(world,player) end
    if door.access=="townhall" then return Townhall.allowed(world,player) end
    if door.access=="staff" then return Clearance.staff(player) end
    if door.access=="apron" then return true end
    return Clearance.listed(player) or Clearance.staff(player)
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

-- Every sentence goes to the officer. The guest only notices that the doors open.
local answers = {
    granted = "Whitelist vergeben",
    refused = "Nicht vergeben · Teamrolle oder Verbindung nicht bestätigt",
    denied = "Nicht vergeben · Dem Lindenboten fehlt in Discord das Recht dafür",
    offline = "Nicht vergeben · Discord ist gerade nicht erreichbar",
    busy = "Eine andere Vergabe läuft noch",
}

-- Only one standing passenger fits the decision. Never pick a player by iteration order.
-- Returns nil when E should operate the chair instead.
function Clearance.grant(world, officer, players)
    if not Clearance.operator(officer) or not Permissions.allows(officer,"grantWhitelist") then return nil end
    local exchange, guest = world.exchange, nil
    local function notice(text)
        if exchange.sim.players[officer.id] == officer then exchange.send(officer.id, "arrival "..text) end
    end
    if not exchange then return nil end
    for _,p in pairs(players) do
        if p ~= officer and not p.flight and Clearance.waiting(p) then
            if guest then
                notice("Bitte nur eine Person auf die Markierung stellen")
                return false
            end
            guest = p
        end
    end
    if not guest or Clearance.listed(guest) then return nil end
    if not guest.created or guest.state.sitting or guest.state.ragdoll or guest.state.lift then
        notice("Eine Person muss auf der Markierung stehen")
        return false
    end
    local name = guest.characterName or guest.name
    local sent, reason = false, "offline"
    if exchange.grants then
        sent, reason = exchange.grants:request(officer, guest, function(status)
            notice(answers[status].." · "..name)
        end)
    end
    notice(sent and "Whitelist wird vergeben · "..name or answers[reason])
    return sent
end

return Clearance
