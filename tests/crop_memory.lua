local visit = require("tests.crop_crowd")

-- Pause only at GPU boundaries when an external sampler reads the process footprint.
local function sample(phase)
    assert(window.syncGPU())
    print(("memory %s lua_mib=%.1f"):format(phase, collectgarbage("count") / 1024))
    if arg[6] == "sample" then
        io.flush()
        assert(io.read("*l") == "continue")
    end
end

-- Cross the range boundary twice, first quickly and then with enough time for texture retirement.
return function(client)
    local longest = 0
    local function frames(count)
        for _ = 1, count do
            local before = clock.now()
            client:render(before)
            longest = math.max(longest, clock.now() - before)
        end
    end
    client.session.deadline = math.huge
    frames(150)
    sample("city")
    for pair = 1, tonumber(arg[5]) or 4 do
        print("pair", pair)
        visit(client, sample)
        frames(4)
        sample("brief")
        visit(client, sample)
        longest = 0
        local start = clock.now()
        frames(120)
        while clock.now() - start < 0.7 do frames(1) end
        frames(65)
        print(("idle longest_ms=%.2f"):format(1000 * longest))
        sample("idle")
    end
end
