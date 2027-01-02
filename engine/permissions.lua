local Permissions = {}

-- Each permission must explicitly list its allowed roles. No role inherits access.
local grants = {
    adminMenu = {"leadership"},
    directScene = {"gamemaster"},
    postPhoto = {"leadership"},
    airportDoors = {"team"},
    leaveAirport = {"whitelist"},
    whitelistMarks = {"team", "support", "moderation", "development", "leadership"},
    grantWhitelist = {"team", "support", "moderation", "development", "leadership"},
}

function Permissions.allows(player, permission)
    local allowed = grants[permission]
    if not allowed or not player or type(player.teamRoles) ~= "table" then return false end
    for _, role in ipairs(allowed) do
        if player.teamRoles[role] == true then return true end
    end
    return false
end

return Permissions
