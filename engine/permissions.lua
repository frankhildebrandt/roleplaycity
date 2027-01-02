local Permissions = {}

-- Each permission must explicitly list its allowed roles. No role inherits access.
local grants = {
    adminMenu = {"leadership"},
    directScene = {"gamemaster"},
    playCast = {"team"},
    postPhoto = {"leadership"},
    permadeath = {"leadership"},
    airportDoors = {"team"},
    leaveAirport = {"whitelist"},
    whitelistMarks = {"team", "support", "moderation", "development", "leadership"},
    grantWhitelist = {"team", "support", "moderation", "development", "leadership"},
}

-- Whoever plays a guest role keeps the scenes and the way out of the airport, and nothing else.
local lent = {directScene = true, leaveAirport = true}

function Permissions.allows(player, permission)
    local allowed = grants[permission]
    if player and player.guest and not lent[permission] then return false end
    if not allowed or not player or type(player.teamRoles) ~= "table" then return false end
    for _, role in ipairs(allowed) do
        if player.teamRoles[role] == true then return true end
    end
    return false
end

return Permissions
