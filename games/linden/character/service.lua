local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Closet = require("games.linden.closet")
local Basics = require("games.linden.closet.basics")
local Registration = require("games.linden.character.registration")
local venue = require("games.linden.character.venues")
local Economy = require("games.linden.economy.record")
local Arrivals = require("games.linden.klint.airport.arrivals")
local Ranks = require("games.linden.duty.ranks")
local Consent = require("games.linden.character.consent")
local Lineage = require("games.linden.character.lineage")
local Succession = require("games.linden.character.succession")
local Characters = {}

-- Names, precise age and reset permission only travel on the owner's reliable channel.
function Characters.packet(player, status)
    local reset = player.created and not player.guest and player.resetGranted and not player.resetUsed
    return ("profile %s %s %d %d %d %s"):format(status, player.state.look,
        reset and 1 or 0, player.consentDue and 1 or 0, player.characterAge or 0, player.characterName or "-")
end

function Characters.parse(data)
    local status, look, grant, due, age, name = data:match("^profile (%a+) (%S+) ([01]) ([01]) (%d+) (.+)$")
    if not Look.valid(look) then return end
    age = tonumber(age)
    if age == 0 and name == "-" then
        name = nil
    elseif not Registration.valid(name, age) then
        return
    end
    return {status = status, code = look, reset = grant == "1", consentDue = due == "1",
        age = age, name = name, created = name ~= nil}
end

-- Only the public server passes its service and asks for consent. A round among friends has no strangers' streams.
function Characters.join(player, service)
    player.managed = true
    player.consentDue = service and not service.consent:has(player.account) or nil
    player.closet = player.closet or Closet.from(player.state.look)
end

local function fastened(look)
    return look.coatClosure ~= 2 or Outfit.fastening(look) ~= nil
end

-- Whether a look may be worn at all, no matter who owns the clothes.
function Characters.wearable(code)
    return Look.valid(code) and fastened(Look.decode(code))
end

-- Everything put on must hang in the player's own closet, wherever the player changes. A guest role may wear anything.
function Characters.equip(player, code)
    if Ranks.uniform(player.state.duty) or player.state.cuffs or not player.created then return false end
    if not Characters.wearable(code) then return false end
    local before, after = Look.decode(player.state.look), Look.decode(code)
    if not player.guest and not Closet.accepts(player.closet, before, after, venue(player) == "salon") then return false end
    player.state.look = code
    return true
end

-- Put another figure in the place of this one, but only after its profile is durable.
local function replace(sim, player, fresh)
    Characters.join(fresh)
    if sim.game.arrive then sim.game.arrive(sim.world, fresh, sim.present, player) end
    if sim.profiles and not sim.profiles:save(fresh) then
        if sim.world.occupants then sim.world.occupants:remove(fresh) end
        return false
    end
    sim:replace(player, fresh)
    return true
end

-- The new figure starts where its player may register. A reset keeps the money, and its grant is used up with it.
local function create(sim, player, action, age, look, name)
    local reset = action == "reset"
    if reset then
        if not player.created or not player.resetGranted or player.resetUsed or not sim.profiles then return "denied" end
    elseif action ~= "start" or player.created then
        return "denied"
    end
    if not Registration.valid(name, age) or not Characters.wearable(look) then return "invalid" end
    local closet = Basics.closet(look)
    if not closet then return "invalid" end
    local fresh = sim.game.spawn(player.id, player.name)
    if not Arrivals.assign(sim, player, fresh) then return "busy" end
    fresh.economy = Economy.new(player.economy)
    fresh.created, fresh.characterAge, fresh.characterName = true, age, name
    fresh.state.look, fresh.closet = look, closet
    if reset then Lineage.reset(fresh, player) else Lineage.keep(fresh, player) end
    if not replace(sim, player, fresh) then return "error" end
    if reset then require("games.linden.tattoos.journal").discard(sim.profiles.store, player) end
    return reset and "reset" or "saved"
end

-- Leave a dead figure behind and go on to the registration of the next one.
local function depart(sim, player)
    if not player.dead then return "denied" end
    local fresh = sim.game.spawn(player.id, player.name)
    Succession.follow(fresh, player)
    if not sim.profiles:secure(player) or not replace(sim, player, fresh) then return "error" end
    return "departed"
end

-- Movement, actions and voice count only for a registered figure whose player accepted the rules.
function Characters.ready(player)
    return not player.managed or player.created and not player.consentDue
end

function Characters.request(sim, player, data)
    if data:sub(1, 6) == "agree " then
        if data ~= "agree " .. Consent.version then return "denied" end
        if player.consentDue then sim.service.consent:keep(player.account) end
        player.consentDue = nil
        return "agreed"
    end
    if player.consentDue then return "denied" end
    if player.economy.rest > 0 and not player.dead or player.hidden then return "busy" end
    if sim.tick < (player.nextEdit or 0) then return "busy" end
    player.nextEdit = sim.tick + 5
    if data == "depart" then return depart(sim, player) end
    if player.dead then return "denied" end
    if data:sub(1, 3) == "ch:" then
        local before = player.state.look
        if not Characters.equip(player, data:sub(4)) then return "denied" end
        if sim.profiles and not player.guest and not sim.profiles:save(player) then
            player.state.look = before
            return "error"
        end
        return "saved"
    end
    if player.guest then return "denied" end
    local action, age, code, name = data:match("^(%a+) (%d%d) (%S+) (.+)$")
    return create(sim, player, action, tonumber(age), code, name)
end

return Characters
