local Game = require("games.linden")
local Holdings = require("tests.holdings")

-- Give a connected player a created character and a place on the field. Returns the player on the server.
return function(server, session, name, z)
    local player = server.sim.players[session.id]
    if not player.created then
        local look = Holdings.basic(player.state.look)
        assert(Game.characters.request(server.sim, player, "start 29 " .. look .. " " .. name .. " West") == "saved")
        player = server.sim.players[session.id]
    end
    player.x, player.z, player.yaw = -108, z, 0
    server.sim.interest:update(player)
    return player
end
