-- Keep the two WSS clients in single file through the scanner. Only the escort has Team.
return function(guest, escort, await)
    local function step(client, x, z)
        local p = client.players[client.id]
        local dx, dz = x - p.x, z - p.z
        local distance = math.sqrt(dx*dx + dz*dz)
        if distance < 0.19 then
            client:move(0,0,false)
            return p.speed == 0
        end
        local scale = math.max(distance, 1.65)
        client:move(dx/scale, dz/scale, true, true)
        return false
    end
    local function walk(x, z)
        await(function()
            local ahead = step(escort, x, z)
            local behind = step(guest, x, z+3)
            return ahead and behind
        end)
    end
    local function gate(z)
        walk(84, z+1.2)
        escort:action("use")
        local tick = escort.tick
        await(function() return escort.tick >= tick+26 and next(escort.open) and next(guest.open) end)
    end
    -- Clear the shared spawn row before walking sideways into the queue.
    local start = guest.players[guest.id]
    await(function() return step(guest, start.x, 13089) end)
    walk(84, 13086)
    gate(13073)
    gate(13056)
    walk(84, 13044)
    assert(not escort.inbox.admin)
end
