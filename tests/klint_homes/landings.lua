-- Only the left lane reaches the next storey. Nobody gets stuck where a stair reaches a storey with thicker walls. Hug both sides and walk on in either direction.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Stock = require("games.linden.klint.homes.stock")
local sim = require("engine.simulation").new(Game)
local world, p = sim.world, sim:join(1, "Nora")
local tight, landings = 0, 0

local function blocked(level, x, z) return Levels.view(world, level):blocked(x, z, Game.radius) end

-- Arrive from one storey at a place the other one may block.
local function arrive(b, from, to, u, v, heading)
    local x, z = b:point(u, v)
    if blocked(from, x, z) then return end
    landings = landings + 1
    if not blocked(to, x, z) then return end
    tight = tight + 1
    p.x, p.z, p.state.floor, p.state.lift, p.vertical = x, z, to, nil, nil
    local dx, dz = b:point(u, v + heading)
    for _ = 1, 4 do
        sim:input(p, {x = dx - x, z = dz - z})
        sim:step()
    end
    assert(not blocked(p.state.floor, p.x, p.z),
        ("Stuck in %s between storeys %d and %d at %.2f"):format(b.id, from, to, u))
    assert((p.x - x)^2 + (p.z - z)^2 < 0.45^2, "Pushed too far in " .. b.id)
end

for _, b in ipairs(Stock.all()) do
    for level = 0, b.top do
        for _, f in ipairs(b.plans[level].flights) do
            for i = 0, 12 do
                local u = f.x - f.side*f.half*i/12
                arrive(b, f.lower, f.upper, u, f.z + f.side*0.01, f.side)
                arrive(b, f.upper, f.lower, u, f.z - f.side*0.01, -f.side)
            end
        end
    end
end
assert(landings > 500 and tight > 10)
print(("Klint housing · %d places beside %d landings let go"):format(tight, landings))
