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
    local function pair(x,z,u,v)
        await(function()
            local a,b = step(escort,x,z),step(guest,u,v)
            return a and b
        end)
    end
    -- Either passenger may spawn in front. Let the escort clear the crossing before the guest moves.
    await(function()
        return step(escort, 103, 13128) and step(guest, 103, 13131)
    end)
    walk(84,13118)
    walk(84,13102)
    walk(84,13086)
    pair(84,13076,84,13080.9)
    pair(70,13073.9,66.5,13080.9)
    pair(65.54,13073.9,66.5,13080.9)
    pair(65.54,13075.3,66.5,13078.15)
    await(function() return escort.inbox.marks and escort.inbox.marks[guest.id] end)
    escort:action("use")
    await(function() return not escort.inbox.marks[guest.id] end)
    await(function() return escort.inbox.arrival and escort.inbox.arrival.text:find("Whitelist vergeben", 1, true) end)
    assert(not guest.inbox.arrival)
    pair(65.54,13073.9,66.5,13080.9)
    pair(70,13073.9,66.5,13080.9)
    pair(70,13079.8,66.5,13080.9)
    pair(70,13081.5,59.85,13080.9)
    pair(59.85,13081.5,59.85,13070)
    pair(59.85,13070,59.85,13059)
    pair(59.85,13059,84,13059)
    pair(84,13060,84,13052)
    pair(84,13047,84,13044)
    assert(not escort.inbox.admin)
end
