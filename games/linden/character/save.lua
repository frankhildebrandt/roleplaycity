local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Registration = require("games.linden.character.registration")
local Voice = require("games.linden.voice")
local place = require("games.linden.character.position")
local Save = {}

local function validPose(point)
    return point and type(point.x) == "number" and math.abs(point.x) < math.huge
        and type(point.z) == "number" and math.abs(point.z) < math.huge
        and type(point.yaw) == "number" and math.abs(point.yaw) <= math.pi
end

-- Round-trip doubles exactly, including positions touching a wall or stair rail.
local function pose(point)
    return ("%.17g %.17g %.17g"):format(point.x, point.z, point.yaw)
end

local function readPose(line)
    local x, z, yaw = line:match("^(%S+) (%S+) (%S+)$")
    local point = {x = tonumber(x), z = tonumber(z), yaw = tonumber(yaw)}
    if validPose(point) then return point end
end

-- Persist only durable character fields. A dash on the last line means creation is still available.
function Save.encode(player)
    local state, standing = player.state, player.standing
    if not Look.valid(state.look) or not Voice.modes[state.mode] then return end
    local floor = state.floor
    if type(floor) ~= "number" or floor % 1 ~= 0 or floor < 0 or floor > 4 then return end
    if not validPose(player) or (state.sitting and not validPose(standing)) then return end
    local wardrobe = player.wardrobe
    if wardrobe == nil then wardrobe = Ownership.initial(state.look) end
    if not Ownership.valid(wardrobe) then return end
    local registration = "-"
    if player.created ~= nil and type(player.created) ~= "boolean" then return end
    if player.resetUsed ~= nil and type(player.resetUsed) ~= "boolean" then return end
    if player.created then
        if not Registration.valid(player.characterName, player.characterAge) then return end
        registration = player.characterAge .. " " .. player.characterName
    end
    return ("linden2 %d %s %s %d %d\n%s\n%s\n%s\n"):format(player.resetUsed and 1 or 0,
        state.look, wardrobe, state.mode, floor, pose(player), state.sitting and pose(standing) or "-", registration)
end

-- Parse a complete versioned record before applying any of its fields to a fresh spawn.
function Save.restore(world, player, players, data, radius)
    if type(data) ~= "string" then return false end
    local record = data:gsub("^linden1 ", "linden2 0 ", 1)
    local reset, look, wardrobe, mode, floor, position, exit, registration =
        record:match("^linden2 ([01]) (%S+) (%S+) (%d) ([0-4])\n([^\n]+)\n([^\n]+)\n([^\n]+)\n$")
    mode, floor = tonumber(mode), tonumber(floor)
    if not Look.valid(look) or not Ownership.valid(wardrobe) or not Voice.modes[mode] then return false end
    local point, standing = readPose(position), readPose(exit)
    if not point or (exit ~= "-" and not standing) then return false end
    local age, name = registration:match("^(%d+) (.+)$")
    age = tonumber(age)
    if registration ~= "-" and not Registration.valid(name, age) then return false end
    if not place(world, player, players, floor, point, standing, radius) then return false end
    player.state.look, player.state.mode = look, mode
    player.wardrobe, player.created, player.resetUsed = wardrobe, registration ~= "-", reset == "1"
    player.characterName, player.characterAge = name, age
    return true
end

return Save
