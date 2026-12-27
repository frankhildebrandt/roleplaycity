-- Leave every other seat free for the player. A render without a player fills the entire room.
local Game = require("games.linden")
local Templates = require("games.linden.editor.templates")

return function(world, player)
    local players = {player}
    local function clear(x, z)
        return not player or (player.x - x)^2 + (player.z - z)^2 > 0.6^2
    end
    local function add(preset, x, z)
        local id = #players + 1
        local actor = Game.spawn(id, Templates.names[preset])
        actor.state.look = Templates.codes[preset]
        actor.x, actor.z = x, z
        players[id] = actor
        return actor
    end
    for i, seat in ipairs(world.grid:at(0, 0).seats) do
        if seat.z > -9.6 and (not player or (i % 2 == 0 and clear(seat.x, seat.z))) then
            local actor = add(i + 1, seat.x, seat.z)
            assert(Game.action(world, actor, players, "use") and actor.state.sitting)
        end
    end
    local x, z = 0.826, -7.623
    if clear(x, z) then
        local host = add(13, x, z)
        host.yaw = 2.92
        assert(not world:blocked(host.x, host.z, Game.radius))
    end
    return players
end
