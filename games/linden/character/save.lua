local Crossing = require("games.linden.character.animation.crossing")
local KCPD = require("games.linden.duty.kcpd")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Registration = require("games.linden.character.registration")
local Voice = require("games.linden.voice")
local place = require("games.linden.character.position")
local Ink = require("games.linden.tattoos.journal")
local Ladder = require("games.linden.walkways.ladder")
local Economy = require("games.linden.economy.record")
local limit = require("engine.profiles").limit
local Save = {attach = Ink.load}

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
    if state.car and standing and standing.floor then floor = standing.floor end
    if type(floor) ~= "number" or floor % 1 ~= 0 or floor < 0 or floor > 6 then return end
    if not validPose(player) or (state.sitting and not validPose(standing)) then return end
    local walk = state.walk or 1
    if type(walk) ~= "number" or walk % 1 ~= 0 or walk < 1 or walk > 6 then return end
    if state.seat and not Crossing.styles[state.seat] then return end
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
    local rank = state.duty or 0
    if type(rank) ~= "number" or rank % 1 ~= 0 or rank < 0 or rank > 10 then return end
    if state.vest and not (KCPD.ranks[rank] and KCPD.vests[state.vest]) then return end
    local economy = Economy.encode(player.economy)
    local ink = player.ink or ""
    if not economy or not Ink.valid(ink) then return end
    if player.economy.rest > 0 and (not player.created or not state.ragdoll
        or state.sitting or state.climb or state.bed) then return end
    local version = player.created and player.cleared and "linden6 1" or "linden5"
    if (state.seat or 1) > 1 then version = ("linden7 %d "):format(state.seat) .. version end
    local header = ("%s %s %s %d %d"):format(version, economy, ink ~= "" and ink or "-", walk, KCPD.pack(state))
    local temporary = state.car or state.bed or state.climb or player.flight or player.shore
    if player.flight then standing, floor = player.flight, player.flight.floor end
    if player.shore then standing, floor = player.shore, 0 end
    if state.climb then standing, floor = Ladder.exit(state) end
    if temporary and not validPose(standing) then return end
    return ("%s %d %s %s %d %d\n%s\n%s\n%s\n"):format(header, player.resetUsed and 1 or 0,
        state.look, wardrobe, state.mode, floor, pose(temporary and standing or player),
        state.sitting and not temporary and pose(standing) or "-", registration)
end

-- Parse a complete versioned record before applying any of its fields to a fresh spawn.
function Save.restore(world, player, players, data, radius)
    if type(data) ~= "string" or #data > limit then return false end
    local record = data:gsub("^linden1 ", "linden2 0 ", 1)
    local seat = tonumber(record:match("^linden7 (%d) "))
    if seat and not Crossing.styles[seat] then return false end
    record = record:gsub("^linden7 %d ", "", 1)
    local cleared = record:match("^linden6 ([01]) ") == "1"
    record = record:gsub("^linden6 [01] ", "linden5 ", 1)
    local economy
    if record:sub(1, 8) == "linden5 " then
        local code, tattoos, rest = record:match("^linden5 (%S+) (%S+) (.+)$")
        economy = Economy.decode(code)
        if not economy then return false end
        record = (tattoos == "-" and "linden3 " or "linden4 " .. tattoos .. " ") .. rest
    end
    local ink = record:match("^linden4 (%S+) ")
    if ink then
        if not Ink.valid(ink) then return false end
        record = record:gsub("^linden4 %S+ ", "linden3 ", 1)
    end
    local restored = {}
    local walk, rank = record:match("^linden3 ([1-6]) (%d%d?) ")
    if walk then
        walk, rank = tonumber(walk), tonumber(rank)
        if not KCPD.read(restored, rank) then return false end
        record = record:gsub("^linden3 %d %d%d? ", "linden2 ", 1)
    end
    local reset, look, wardrobe, mode, floor, position, exit, registration =
        record:match("^linden2 ([01]) (%S+) (%S+) (%d) ([0-6])\n([^\n]+)\n([^\n]+)\n([^\n]+)\n$")
    mode, floor = tonumber(mode), tonumber(floor)
    if not Look.valid(look) or not Ownership.valid(wardrobe) or not Voice.modes[mode] then return false end
    local point, standing = readPose(position), readPose(exit)
    if not point or (exit ~= "-" and not standing) then return false end
    local age, name = registration:match("^(%d+) (.+)$")
    age = tonumber(age)
    if registration ~= "-" and not Registration.valid(name, age) then return false end
    if cleared and registration == "-" then return false end
    if economy and economy.rest > 0 and (standing or registration == "-") then return false end
    if not place(world, player, players, floor, point, standing, radius) then return false end
    player.state.look, player.state.mode, player.state.walk = look, mode, walk or 1
    player.state.seat = seat
    player.wardrobe, player.created, player.resetUsed = wardrobe, registration ~= "-", reset == "1"
    player.characterName, player.characterAge, player.ink = name, age, ink
    player.cleared = cleared or nil
    player.economy = economy or Economy.new()
    if player.economy.rest > 0 then player.state.ragdoll = true end
    if restored.duty and world.roster then
        player.state.duty, player.state.vest = restored.duty, restored.vest
        world.roster:check(player)
    end
    return true
end

return Save
