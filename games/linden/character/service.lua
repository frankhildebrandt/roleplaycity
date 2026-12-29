local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Ownership = require("games.linden.character.ownership")
local Registration = require("games.linden.character.registration")
local venue = require("games.linden.character.venues")
local Economy = require("games.linden.economy.record")
local Characters = {}

-- Names, precise age, unlocks and reset permission only travel on the owner's reliable channel.
function Characters.packet(player, status)
    local reset = player.created and player.resetGranted and not player.resetUsed
    return ("profile %s %s %s %d %d %s"):format(status, player.state.look, player.wardrobe,
        reset and 1 or 0, player.characterAge or 0, player.characterName or "-")
end

function Characters.parse(data)
    local status, look, owned, grant, age, name = data:match("^profile (%a+) (%S+) (%S+) ([01]) (%d+) (.+)$")
    if not Look.valid(look) or not Ownership.valid(owned) then return end
    age = tonumber(age)
    if age == 0 and name == "-" then
        name = nil
    elseif not Registration.valid(name, age) then
        return
    end
    return {status = status, code = look, owned = owned, reset = grant == "1",
        age = age, name = name, created = name ~= nil}
end

local visitor = 0

-- A nearby observer can distinguish sessions without learning an account or a character name.
function Characters.join(player)
    visitor = (visitor + 1) % 1000000000
    player.publicName = "Gast_" .. visitor
    player.managed = true
    player.wardrobe = player.wardrobe or Ownership.initial(player.state.look)
end

-- Validate the actual outer layer, including classic suits expanded by the wardrobe.
local function fastened(look, owned)
    if look.coatClosure ~= 2 then return true end
    local pattern, slot, cut = Outfit.fastening(look)
    return pattern ~= nil and (not owned or Ownership.has(owned, slot, cut))
end

function Characters.equip(player, code)
    if player.state.duty or not player.created or not Look.valid(code) then return false end
    local site = venue(player)
    local current, nextLook = Look.decode(player.state.look), Look.decode(code)
    if not Ownership.accept(player.wardrobe, current, nextLook, site == "salon", site == "shop") then return false end
    local owned = site == "shop" and Ownership.add(player.wardrobe, nextLook) or player.wardrobe
    if not fastened(nextLook, owned) then return false end
    player.wardrobe, player.state.look = owned, code
    return true
end

-- Publish the new character only after the replacement profile, including the used grant, is durable.
local function create(sim, player, action, age, look, name)
    local reset = action == "reset"
    if reset then
        if not player.created or not player.resetGranted or player.resetUsed or not sim.profiles then return "denied" end
    elseif action ~= "start" or player.created then
        return "denied"
    end
    if not Registration.valid(name, age) or not Look.valid(look) or not fastened(Look.decode(look)) then return "invalid" end
    local fresh = sim.game.spawn(player.id, player.name)
    fresh.economy = Economy.new(player.economy)
    fresh.created, fresh.characterAge, fresh.characterName = true, age, name
    fresh.state.look, fresh.resetUsed = look, reset or player.resetUsed
    Characters.join(fresh)
    fresh.teamRoles = player.teamRoles
    if sim.game.arrive then sim.game.arrive(sim.world, fresh, sim.players, player) end
    if sim.profiles and not sim.profiles:save(fresh) then
        if sim.world.occupants then sim.world.occupants:remove(fresh) end
        return "error"
    end
    if reset then require("games.linden.tattoos.journal").discard(sim.profiles.store, player) end
    if sim.game.depart then sim.game.depart(sim.world, player) end
    fresh.snapshots, fresh.voiceBudget = player.snapshots, player.voiceBudget
    fresh.resetGranted, fresh.nextEdit = player.resetGranted, player.nextEdit
    if sim.service then sim.service:leave(player) end
    sim.interest:remove(player)
    sim.players[player.id] = fresh
    sim.interest:update(fresh)
    if sim.service then
        sim.service.send(fresh.id, "renew")
        sim.service:join(fresh)
    end
    return reset and "reset" or "saved"
end

function Characters.request(sim, player, data)
    if player.economy.rest > 0 then return "busy" end
    if sim.tick < (player.nextEdit or 0) then return "busy" end
    player.nextEdit = sim.tick + 5
    if data:sub(1, 3) == "ch:" then
        local before, owned = player.state.look, player.wardrobe
        if not Characters.equip(player, data:sub(4)) then return "denied" end
        if sim.profiles and not sim.profiles:save(player) then
            player.state.look, player.wardrobe = before, owned
            return "error"
        end
        return "saved"
    end
    local action, age, code, name = data:match("^(%a+) (%d%d) (%S+) (.+)$")
    return create(sim, player, action, tonumber(age), code, name)
end

return Characters
