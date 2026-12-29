local Game = require("games.linden")
local templates = require("games.linden.editor.templates")
local parties = {
    trau = {{1.84,5.45}, {2.94,5.45}, {-1.84,3.05}, {-0.57,13,-1.69}, {0.57,13,-1.44}, {0,15.46,1.57}},
    kino = {{-1.538,6.32}, {-2.542,6.32}, {1.538,8.77}, {2.542,11.22}, {-4.94,3.25,1.57}},
    surf = {{5.35,4.71}, {6.47,4.71}, {-1.4,9.34,1.57}, {-5.6,5.17,-1.57}},
    segelbar = {{1.62,2.88}, {3.34,2.88}, {-0.9,9.5,1.57}, {-1,6.86,-1.57}},
    putt = {{3.62,4.635}, {4.74,4.635}, {-0.47,9.73,-1.91}, {-5.5,3.91,1.57}},
}

-- Seats are acquired with the same interaction as a player. Standing staff face the counter.
return function(world, site, player)
    local actors = {player}
    for i, spot in ipairs(parties[site.id]) do
        local x, depth, yaw = unpack(spot)
        local guest = Game.spawn(i+1,templates.names[i+1])
        guest.state.look = templates.codes[i+1]
        guest.x, guest.z, guest.yaw = site.x+depth, site.z+x, yaw or -site.yaw
        if not yaw then guest.x = guest.x+1.13 end
        assert(not world:blocked(guest.x,guest.z,Game.radius), site.id)
        if not yaw then
            assert(Game.action(world,guest,actors,"use") and guest.state.sitting, site.id)
            assert(math.abs(guest.x-site.x-depth)+math.abs(guest.z-site.z-x) < 0.001)
        end
        actors[i+1] = guest
    end
    return actors
end
