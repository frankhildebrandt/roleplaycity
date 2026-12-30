-- Measure outfit selection including fitting and GPU upload. Keep the last outfit alive for the repeat.
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")

local function measure(look)
    local start = clock.now()
    local _, parts = Wardrobe.fit(look)
    assert(window.syncGPU())
    return 1000 * (clock.now() - start), parts
end

for body = 1, 2 do
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.top, look.bottom = body, 8, 8, 16, 60
    look.hair, look.socks, look.shoes = 59, 4, 4
    local _, previous = measure(look)
    for cut = 270, 279 do
        look.top = cut
        local cold, current = measure(look)
        assert(current.worn.top.mesh ~= previous.worn.top.mesh)
        local times, dyes = {}, {}
        for i = 1, 11 do
            local elapsed, repeated = measure(look)
            assert(repeated.worn.top.mesh == current.worn.top.mesh)
            times[i] = elapsed
        end
        for i = 1, 11 do
            look.topColor = i
            local elapsed, dyed = measure(look)
            assert(dyed.worn.top.mesh == current.worn.top.mesh)
            dyes[i] = elapsed
        end
        table.sort(times)
        table.sort(dyes)
        print(("crop body=%d top=%d first_ms=%.3f repeat_ms=%.3f dye_ms=%.3f")
            :format(body, cut, cold, times[6], dyes[6]))
        previous = current
    end
end
return true
