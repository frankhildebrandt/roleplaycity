local Game = require("games.linden")
local Places = require("games.linden.economy.places")
local Studios = require("games.linden.tattoos.studios")
local lockers = require("games.linden.duty.rooms")
local venue = require("games.linden.character.venues")
local Service = {}

-- What E opens at a counter, in a shop or at a locker: the order panel "pockets", the "editor", or nothing. A door or a
-- seat within reach comes first. Whoever already sits at a bar orders from there.
function Service.at(world, player, session)
    if not player.state or player.state.car then return end
    if Studios.clinic(player) and Studios.ready(player) then return "editor" end
    local busy = Game.interaction(world, player, session.players)
    if busy and busy ~= "stand" then return end
    if session.managed and Places.at(world, player) then return "pockets" end
    if busy then return end
    if lockers.at(player) or Studios.at(player) or session.managed and venue(player) then return "editor" end
end

return Service
