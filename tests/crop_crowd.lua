-- Feed real replicated actor states to the offline loading check after the first scene.
return function(client, inspect)
    local Look = require("games.linden.character.look")
    local varied = arg[4] == "varied"
    local players = client.session.players
    for id = 2, 11 do
        local state = client.game.spawn(id, "Test" .. id)
        local look = Look.neutral()
        look.body, look.top, look.outfit, look.trousers, look.bottom = id % 2 + 1, 268 + id, 8, 8, 60
        if varied then
            look.age = 1 + id % 3
            look.skin = 1 + 2 * math.floor((id - 2) / 4)
        end
        state.state.look = Look.encode(look)
        state.x = players[1].x + id
        players[id] = state
    end
    client.session.tick = client.session.tick + 1
    client:poll(0)
    local actors = client.actors.visible
    for id = 2, 11 do assert(actors[id].cropJobs, "missing prefetch") end
    local first
    local start, previous, frames = clock.now(), 0, 0
    repeat
        local before = clock.now()
        client:render(before)
        frames = frames + 1
        local done, shown = 0, 0
        for id = 2, 11 do
            local avatar = client.scene.avatars[id]
            if avatar then shown = shown + 1 end
            if not avatar then
                assert(actors[id].cropJobs)
            elseif actors[id].cropJobs then
                assert(avatar.provisional and avatar.look.outfit == 4)
            else
                assert(avatar.look.top == id + 268)
                if varied then
                    assert(avatar.look.age == 1 + id % 3 and avatar.look.skin == 1 + 2 * math.floor((id - 2) / 4))
                end
                done = done + 1
            end
        end
        assert(shown <= done + 1 and shown <= frames and (varied or client.scene.avatars[2]))
        local now = clock.now()
        if shown > 0 and not first then first = now end
        print(("arrival frame=%d fitted=%d shown=%d render_ms=%.2f"):format(frames, done, shown, 1000 * (now - before)))
        assert(done - previous <= 1 and clock.now() - start < 10)
        previous = done
    until previous == 10
    print(("arrival first_ms=%.2f complete_ms=%.2f"):format((first - start) * 1000, (clock.now() - start) * 1000))
    if inspect then inspect("fitted") end
    local lined = client.scene.avatars[10].parts
    for id = 2, 11 do players[id] = nil end
    client.session.tick = client.session.tick + 1
    client:poll(0)
    client:render(clock.now())
    for id = 2, 11 do assert(not client.scene.avatars[id]) end
    assert(not lined.photos, "The departed wearer of top 278 still owns its skin photos")
end
