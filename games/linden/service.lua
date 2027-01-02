local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Places = require("games.linden.economy.places")
local Actions = require("games.linden.economy.actions")
local Studios = require("games.linden.tattoos.studios")
local lockers = require("games.linden.duty.rooms")
local front = require("games.linden.ground.front")
local venue = require("games.linden.character.venues")
local Service = {}

-- A door or a seat that is closer than the bag or the cupboard keeps the key. Whoever gets up or breaks a door open does
-- not look into a bag.
local kept = {stand = true, pry = true}

local function bag(world, player, inbox, busy, target)
    if kept[busy] then return end
    local item = front(world, player, inbox)
    if item and Goods[item.spot.id].sealed then item = nil end
    local distance, key = item and item.distance, item and item.key
    if not item and inbox and inbox.homes and not Actions.handsBusy(player) then
        local stores, away = inbox.homes:stores(world, player)
        if stores[1] then distance, key = away, stores[1].key end
    end
    if not distance then return end
    local nearer = target and target.x and (target.x-player.x)^2 + (target.z-player.z)^2 < distance^2
    return not nearer and key
end

-- What E opens at a counter, in a shop or at a locker: the order panel "pockets", the "editor", or nothing. A door or a
-- seat within reach comes first. Whoever already sits at a bar orders from there. A bag on the ground in front opens
-- in the pockets too, its name follows as the second value. So does the first cupboard or shelf of something rented.
function Service.at(world, player, session)
    if not player.state or player.state.car then return end
    if Studios.clinic(player) and Studios.ready(player) then return "editor" end
    local busy, target = Game.interaction(world, player, session.players)
    local counter = (not busy or busy == "stand") and session.managed and Places.at(world, player)
    if counter then return "pockets" end
    local key = session.managed and bag(world, player, session.inbox, busy, target)
    if key then return "pockets", key end
    if busy then return end
    if lockers.at(player) or Studios.at(player) or session.managed and venue(player) then return "editor" end
end

return Service
