local Crossing = require("games.linden.character.animation.crossing")
local KCPD = require("games.linden.duty.kcpd")
local Ranks = require("games.linden.duty.ranks")
local Look = require("games.linden.character.look")
local Closet = require("games.linden.closet")
local Registration = require("games.linden.character.registration")
local Voice = require("games.linden.voice")
local place = require("games.linden.character.position")
local Ink = require("games.linden.tattoos.journal")
local Economy = require("games.linden.economy.record")
local Extras = require("games.linden.character.extras")
local Succession = require("games.linden.character.succession")
local limit = require("engine.profiles").limit
local Whereabouts = require("games.linden.character.whereabouts")
local Save = {attach = Ink.load}

-- The first lasting field that no record can hold. Nothing is wrong in the usual case.
local function fault(player)
    local state = player.state
    local walk, rank = state.walk or 1, state.duty or 0
    if not Look.valid(state.look) then return "look" end
    if not Voice.modes[state.mode] then return "voice" end
    if type(walk) ~= "number" or walk % 1 ~= 0 or walk < 1 or walk > 6 then return "walk" end
    if state.legPose and not Crossing.styles[state.legPose] then return "sitting style" end
    if player.created ~= nil and type(player.created) ~= "boolean" then return "registration" end
    if player.resetUsed ~= nil and type(player.resetUsed) ~= "boolean" then return "reset" end
    if player.created and not Registration.valid(player.characterName, player.characterAge) then return "registration" end
    if type(rank) ~= "number" or rank % 1 ~= 0 or rank < 0 or rank > 15 then return "duty" end
    if state.vest and not (KCPD.uniformed(rank) and KCPD.vests[state.vest]) then return "vest" end
    if not Ink.valid(player.ink or "") then return "tattoos" end
end

-- Persist only durable character fields. A dash for the registration means creation is still available. What cannot be saved
-- returns nothing and the field at fault. A place that cannot be saved must not hold back money, things and clothes: with
-- the previous record the figure stays at its place from there, and the field at fault follows as the second value.
function Save.encode(player, previous)
    local state, wrong = player.state, fault(player)
    if wrong then return nil, wrong end
    local economy, reason = Economy.encode(player.economy)
    if not economy then return nil, reason end
    if player.economy.rest > 0 and not player.created then return nil, "registration" end
    local floor, place, exit = Whereabouts.describe(player)
    if not floor then
        reason = place
        if previous then floor, place, exit = Whereabouts.last(previous) end
        if not floor then return nil, reason end
    end
    local registration = player.created and player.characterAge .. " " .. player.characterName or "-"
    -- Mode 1 was the former counter stamp. Only a confirmed Discord role is stored now.
    local whitelist = player.created and player.whitelisted and 2 or 0
    -- Older servers only understand the ten uniforms. The roster keeps shifts in plain clothes.
    local uniform = Ranks.uniform(state.duty or 0) and KCPD.pack(state) or 0
    local ink = player.ink or ""
    local header = ("linden7 %d %s %s %d %d"):format(whitelist, economy, ink ~= "" and ink or "-", state.walk or 1, uniform)
    if (state.legPose or 1) > 1 then header = ("linden8 %d "):format(state.legPose) .. header end
    local extras, lost = Extras.encode(player)
    return ("%s %d %s %d %d\n%s\n%s\n%s\n"):format(header, player.resetUsed and 1 or 0,
        state.look, state.mode, floor, place, exit, registration)
        .. Closet.encode(player.closet or Closet.from(state.look)) .. extras, reason or lost
end

-- Records up to version 6 end with the registration and name single cuts and colours the player had unlocked.
-- That wardrobe is given up once: only the private outfit worn now becomes finished pieces.
local function upgrade(data)
    local record = data:gsub("^linden1 ", "linden2 0 ", 1)
    return (record:gsub("^(linden[2-6] .-) ([0-9a-f]+) (%d [0-6]\n[^\n]+\n[^\n]+\n[^\n]+\n)$", "%1 %3", 1))
end

-- Split off the finished pieces and hand over the rest in the layout of version 6.
local function split(data)
    local head, closet = data:match("^linden7 ([012] [^\n]+\n[^\n]+\n[^\n]+\n[^\n]+\n)(.*)$")
    if not head then return data:match("^linden[1-6] ") and upgrade(data) end
    return "linden6 " .. head, Closet.decode(closet) or false
end

-- What to call a copy of a record that is about to change for good: the time of a death, or the last version that could
-- read a record from before bags became objects of their own. Nothing for current ones.
function Save.former(data)
    local label = Succession.label(data)
    if label then return label end
    local economy = data:gsub("^linden8 %d ", ""):match("^linden7 %d (%S+)")
    return not (economy and economy:find(":B", 1, true)) and "2027.01.2" or nil
end

-- How often the economy in a record was booked, to compare it with a booking that a crash may have cut off.
function Save.revision(data)
    return tonumber((data:gsub("^linden8 %d ", ""):match("^linden7 %d (%d+):")))
end

-- Parse a complete versioned record before applying any of its fields to a fresh spawn.
local function restore(world, player, players, data, radius)
    if type(data) ~= "string" or #data > limit then return false end
    local pose = tonumber(data:match("^linden8 (%d) linden7 "))
    if pose then
        if pose < 2 or not Crossing.styles[pose] then return false end
        data = data:sub(#"linden8 0 " + 1)
    end
    local extras
    data, extras = Extras.split(data)
    local record, closet = split(data)
    if not record or closet == false then return false end
    local mode6 = record:match("^linden6 ([012]) ")
    record = record:gsub("^linden6 [012] ", "linden5 ", 1)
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
    local reset, look, mode, floor, position, exit, registration =
        record:match("^linden2 ([01]) (%S+) (%d) ([0-6])\n([^\n]+)\n([^\n]+)\n([^\n]+)\n$")
    mode, floor = tonumber(mode), tonumber(floor)
    if not Look.valid(look) or not Voice.modes[mode] then return false end
    local point, standing = Whereabouts.read(position), Whereabouts.read(exit)
    if not point or (exit ~= "-" and not standing) then return false end
    local age, name = registration:match("^(%d+) (.+)$")
    age = tonumber(age)
    if registration ~= "-" and not Registration.valid(name, age) then return false end
    if (mode6 == "1" or mode6 == "2") and registration == "-" then return false end
    if economy and economy.rest > 0 and (standing or registration == "-") then return false end
    if not place(world, player, players, floor, point, standing, radius) then return false end
    player.state.look, player.state.mode, player.state.walk = look, mode, walk or 1
    player.state.legPose = pose
    player.closet, player.created, player.resetUsed = closet or Closet.from(look), registration ~= "-", reset == "1"
    player.characterName, player.characterAge, player.ink = name, age, ink
    player.whitelisted = mode6 == "2" or nil
    player.economy = economy or Economy.new()
    if player.economy.rest > 0 then player.state.ragdoll = true end
    if not Extras.decode(player, extras) then return false end
    if world.roster then
        player.state.duty, player.state.vest = restored.duty, restored.vest
        world.roster:check(player)
    end
    return true
end

-- Whoever comes back to a dead figure goes on with the next one. The place of the body must not keep anybody out.
function Save.restore(world, player, players, data, radius)
    if type(data) ~= "string" or not Succession.label(data) then return restore(world, player, players, data, radius) end
    local former = {name = player.name, x = player.x, z = player.z, yaw = player.yaw, state = {}}
    if not restore(world, former, players, data, radius) then return false end
    Succession.follow(player, former)
    return true
end

return Save
