-- The meshes of a cable tie and of a rope around two wrists. Local X runs from the right wrist to the left one, Y along the
-- forearms towards the hands and Z away from the back. Each way between the wrists gets a mesh of its own, in steps.
local plastic, lock, cut = 0x202427, 0x2c3236, 0x8e979b
local hemp, strand, frayed = 0xb49a72, 0x97805a, 0xd6c6a4
local sqrt, cos, sin, pi = math.sqrt, math.cos, math.sin, math.pi
local step, built = 0.004, {}

-- Call "piece" for every straight part of a loop that is pulled around two round wrists, "sides" of them for each.
local function around(gap, radius, sides, piece)
    local function corner(i)
        local right = i <= sides
        local angle = (right and i or i - 1) * pi / sides - pi / 2
        return (right and gap or -gap) / 2 + radius * cos(angle), radius * sin(angle)
    end
    local count = 2 * sides + 2
    for i = 1, count do
        local x, z = corner(i - 1)
        local u, w = corner(i % count)
        piece(x, z, u, w, i)
    end
end

-- A band that is pulled tight through its lock. The rest of it was cut off.
local function cable(g, gap, radius, near)
    local sides = near and 9 or 4
    around(gap, radius, sides, function(x, z, u, w)
        local dx, dz = u - x, w - z
        g:box((x + u) / 2, 0, (z + w) / 2, sqrt(dx*dx + dz*dz) + 0.0006, 0.0075, 0.0022, plastic, math.atan2(-dz, dx))
    end)
    if not near then return end
    g:box(0.008, 0, radius + 0.0030, 0.0125, 0.0120, 0.0080, lock)
    g:box(-0.0095, 0.0005, radius + 0.0070, 0.0280, 0.0060, 0.0018, plastic, 0.30)
    g:box(-0.0230, 0.0005, radius + 0.0112, 0.0014, 0.0061, 0.0019, cut, 0.30)
end

-- One cord across the turns in front of the hands and behind them, and the parts that join both.
local function cinch(g, radius, thick)
    for side = -1, 1, 2 do
        local x, y, z = side * 0.0038, 0.0178, radius + 0.005
        g:tube(x, -y, z, -x, y, z, thick, thick, 6, side == 1 and hemp or strand)
        g:tube(x, y, -z, x, -y, -z, thick, thick, 6, hemp)
        g:tube(x, y, z, x, y, -z, thick, thick, 6, strand)
        g:tube(x, -y, z, x, -y, -z, thick, thick, 6, strand)
    end
end

local function knot(g, radius, thick)
    g:oval(0, 0, radius + 0.011, 0.0105, 0.0090, 0.0075, 10, hemp)
    for side = -1, 1, 2 do
        local x = side * 0.021
        g:tube(side * 0.005, 0.004, radius + 0.013, x, 0.030, radius + 0.012, thick, thick, 6, side == 1 and hemp or strand)
        g:tube(x, 0.030, radius + 0.012, x * 1.15, 0.039, radius + 0.011, thick, 0.0062, 6, frayed)
    end
end

-- Four turns that climb from one to the next.
local function rope(g, gap, radius, near)
    local thick = 0.0036
    radius = radius + 0.002
    if not near then
        return around(gap, radius, 4, function(x, z, u, w) g:tube(x, 0, z, u, 0, w, 0.011, 0.011, 4, hemp) end)
    end
    local sides, turns = 8, 4
    local climb = 2 * thick / (2 * (sides + 1))
    for n = 1, turns do
        local base = (n - 1 - turns / 2) * 2 * thick
        around(gap, radius, sides, function(x, z, u, w, i)
            g:tube(x, base + (i - 1) * climb, z, u, base + i * climb, w, thick, thick, 6, i % 2 == 0 and hemp or strand)
        end)
    end
    cinch(g, radius, thick)
    knot(g, radius, thick)
end

local draws = {cable, rope}

-- "kind" is state.tie, "gap" the way between the middles of both wrists and "radius" their size, in metres.
return function(kind, gap, radius, near)
    local steps = math.floor(gap / step + 0.5)
    local key = ("%d %d %.3f %s"):format(kind, steps, radius, tostring(near))
    if not built[key] then
        built[key] = Geometry.new()
        draws[kind](built[key], steps * step, radius, near)
        built[key]:upload()
    end
    return built[key]
end
