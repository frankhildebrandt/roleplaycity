-- Run with luajit tests/occupants_benchmark.lua. No game, host or network is involved.
local Occupants = require("engine.world.occupants")
local radius, frames = 0.32, 1200

local function ground(player, x, z)
    return 0.07*x + 0.12*z + (player.state.lift or 0)
end

-- Neighbouring rows and columns walk towards one another, then reverse.
local function scene(count, spacing)
    local players = {}
    for i = 0, count - 1 do
        local column, row = i % 16, math.floor(i / 16)
        players[i + 1] = {
            x = (column - 7.5)*spacing, z = (row - 3.5)*spacing, state = {},
            dx = column % 2 == 0 and 0.06 or -0.06, dz = row % 2 == 0 and 0.04 or -0.04,
        }
    end
    return players
end

local function step(crowd, players, tick)
    local sign = tick % 16 < 8 and 1 or -1
    local blocked = 0
    crowd:begin(players, ground)
    for _, player in ipairs(players) do
        local x, z = player.x + sign*player.dx, player.z + sign*player.dz
        if crowd:blocked(player, x, player.z) then blocked = blocked + 1 else player.x = x end
        if crowd:blocked(player, player.x, z) then blocked = blocked + 1 else player.z = z end
        crowd:update(player)
    end
    return blocked
end

local function run(count, spacing)
    local players, crowd = scene(count, spacing), Occupants.new(radius)
    for tick = 0, 159 do step(crowd, players, tick) end
    local samples, blocked = {}, 0
    for i = 1, frames do
        local start = os.clock()
        blocked = blocked + step(crowd, players, i - 1)
        samples[i] = (os.clock() - start)*1000000
    end
    table.sort(samples)
    assert((blocked > 0) == (spacing < 1))
    for i, a in ipairs(players) do
        for j = i + 1, count do
            local b = players[j]
            assert((a.x - b.x)^2 + (a.z - b.z)^2 >= (2*radius)^2 - 1e-10)
        end
    end
    print(("occupants players=%d spacing=%.2f ticks=%d blocked=%d median_us=%.1f p95_us=%.1f")
        :format(count, spacing, frames, blocked, samples[frames/2], samples[frames*0.95]))
end

run(128, 4)
for _, count in ipairs({16, 64, 128}) do run(count, 0.8) end
