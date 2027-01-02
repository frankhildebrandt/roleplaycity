local Permissions = require("engine.permissions")

local function denied(player)
    assert(not Permissions.allows(player, "adminMenu"))
    assert(not Permissions.allows(player, "postPhoto"))
    assert(not Permissions.allows(player, "directScene"))
    assert(not Permissions.allows(player, "leaveAirport"))
    for _, permission in ipairs({"", "*", "unknown", "reset", "team", "support", "moderation", "development", "leadership"}) do
        assert(Permissions.allows(player, permission) == false)
    end
    assert(Permissions.allows(player, nil) == false)
end

denied(nil)
denied({})
denied({teamRoles = {}})
denied({teamRoles = {unknown = true, ["*"] = true}, resetGranted = true})

local all = {}
for _, role in ipairs({"team", "support", "moderation", "development", "admin"}) do
    denied({teamRoles = {[role] = true}})
    all[role] = true
end
denied({teamRoles = all, resetGranted = true})
denied({teamRoles = {leadership = 1}})
local leader = {teamRoles = {leadership = true}}
assert(Permissions.allows(leader, "adminMenu"))
assert(Permissions.allows(leader, "postPhoto"))
assert(not Permissions.allows(leader, "airportDoors"))
assert(not Permissions.allows(leader, "directScene"), "The leadership does not inherit the scenes")
local master = {teamRoles = {gamemaster = true}}
assert(Permissions.allows(master, "directScene"))
for _, rule in ipairs({"adminMenu", "postPhoto", "airportDoors", "leaveAirport", "whitelistMarks", "grantWhitelist",
                       "playCast"}) do
    assert(not Permissions.allows(master, rule), "A game master only directs scenes")
end
local guide = {teamRoles = {team = true}}
assert(Permissions.allows(guide, "airportDoors") and Permissions.allows(guide, "playCast"))
assert(not Permissions.allows({teamRoles = {team = true}, guest = {}}, "playCast"))
assert(not Permissions.allows(guide, "postPhoto"))
local both = {teamRoles = {team = true, leadership = true}}
for _, rule in ipairs({"adminMenu", "postPhoto", "airportDoors"}) do
    assert(Permissions.allows(both, rule))
end
assert(not Permissions.allows(both, "leaveAirport"))
local guest = {teamRoles = {whitelist = true}}
assert(Permissions.allows(guest, "leaveAirport"))
for _, rule in ipairs({"adminMenu", "postPhoto", "airportDoors", "whitelistMarks"}) do
    assert(not Permissions.allows(guest, rule))
end
for _, role in ipairs({"team", "support", "moderation", "development", "leadership"}) do
    assert(Permissions.allows({teamRoles = {[role] = true}}, "whitelistMarks"))
end
assert(not Permissions.allows(leader, "leadership") and not Permissions.allows(leader, "reset"))
