-- Approach each place from its own aisle and sit through the regular use action.
local Conference = {}
local Demo = require("games.polizei")
local Levels = require("games.polizei.levels")

function Conference.position(player, site, i)
    local side, index = i <= 7 and -1 or 1, (i - 1) % 7 - 3
    local x, z = 2.66 + side*1.845, -5.548 + index*.90
    if i == 15 then x, z = 2.66, -10.031 end
    player.x, player.z = site.x + site.c*x + site.s*z, site.z - site.s*x + site.c*z
    player.state.floor = 2
end

function Conference.test(world, site)
    local actors, taken = {}, {}
    local top = Levels.view(world, 2)
    for i = 1, 15 do
        local person = Demo.spawn(i, "Gast" .. i)
        actors[i] = person
        Conference.position(person, site, i)
        assert(not top:blocked(person.x, person.z, Demo.radius))
        local verb, seat = Demo.interaction(world, person, actors)
        assert(verb == "sit" and not taken[seat], "Missing briefing seat " .. i)
        assert(Demo.action(world, person, actors, "use") and person.state.sitting)
        assert(person.x == seat.x and person.z == seat.z)
        taken[seat] = true
    end
    local guest = Demo.spawn(16, "Reserve")
    Conference.position(guest, site, 4)
    assert(not Demo.interaction(world, guest, actors), "Seat was assigned twice")
    guest.state.floor = 1
    assert(Demo.voice.gain(world, guest, actors[4]) == 0)
    assert(Demo.voice.gain(world, actors[1], actors[15]) > 0)
    for _, person in ipairs(actors) do
        assert(Demo.action(world, person, actors, "use") and not person.state.sitting)
        assert(not top:blocked(person.x, person.z, Demo.radius))
    end
end

return Conference
