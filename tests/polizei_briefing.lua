-- Sixteen concurrent local clients. One seat in the office is independent of the fifteen at the table.
local Session = require("engine.client.session")
local Demo = require("games.polizei")
local Conference = require("tests.polizei_conference")
local Templates = require("games.linden.editor.templates")
local Look = require("games.linden.character.look")

local function team(server, client, second)
    local sessions = {client.session, second}
    local names = {"Mika", "Henrik", "Elif", "Ruben", "Viola", "Till", "Lynn", "Bela", "Juno",
                   "Oskar", "Hannah", "Ole", "Kira", "Theo"}
    for _, name in ipairs(names) do
        sessions[#sessions+1] = Session.new(Demo, {host = "127.0.0.1", port = server.host:port(), name = name})
    end
    return sessions
end

local function await(server, sessions, ready)
    local deadline = clock.now() + 6
    repeat
        server:poll(1)
        server:update()
        local complete = true
        for _, peer in ipairs(sessions) do
            peer:poll()
            assert(not peer.closed, peer.status)
            if not peer.id or peer.count ~= 16 or not ready(peer) then complete = false end
        end
        if complete then return end
    until clock.now() >= deadline
    error("Not all briefing clients saw the expected state")
end

local function seated(expected)
    return function(peer)
        local atTable, inOffice = 0, 0
        for _, person in pairs(peer.players) do
            if person.state.floor ~= 2 or person.state.sitting ~= expected then return false end
            if person.x < Demo.sites.stadt.x - 2.25 then inOffice = inOffice + 1
            else atTable = atTable + 1 end
        end
        return atTable == 15 and inOffice == 1
    end
end

local function prepare(sim, sessions)
    local site = sim.world.objects:group(Demo.sites.stadt)
    for i, peer in ipairs(sessions) do
        local person = sim.players[peer.id]
        local look = Look.decode(Templates.codes[2 + (i-1) % (#Templates.names-1)])
        look.outfit, look.dye, look.pants = 3, i%4 == 0 and 8 or 5, 2
        person.state.look = Look.encode(look)
        if i == 16 then
            person.x, person.z, person.state.floor = site.x - 4.17, site.z - 9.597, 2
        else
            Conference.position(person, site, i == 1 and 15 or i - 1)
        end
        assert(Demo.interaction(sim.world, person, sim.players) == "sit")
    end
end

return function(server, client, second, capture)
    local sim, sessions = server.sim, team(server, client, second)
    await(server, sessions, function(peer) return sim.tick >= (sim.players[peer.id].nextAction or 0) end)
    prepare(sim, sessions)
    await(server, sessions, seated(false))
    for _, peer in ipairs(sessions) do peer:action("use") end
    await(server, sessions, seated(true))
    client.briefing = client.session.players
    client.camera.seated = nil
    capture("konferenzblick", 4)
    assert(client.camera.seated == 1 and client.camera.eye.y > sim.world:height(client.camera.eye.x, client.camera.eye.z) + 8.6)
    for id, actor in pairs(client.actors.visible) do
        assert(actor.state.floor == 2 and client.scene.avatars[id].motion.ground > 7.6)
    end
    await(server, sessions, function(peer) return sim.tick >= sim.players[peer.id].nextAction end)
    for _, peer in ipairs(sessions) do peer:action("use") end
    await(server, sessions, seated(false))
    for i = 3, #sessions do sessions[i]:close("OK") end
    print("PASS 16 connected clients, 15 seated in briefing plus one in the office, camera, standing")
end
