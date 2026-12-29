local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Buildings = require("games.linden.island.buildings")
local Lanes = require("games.linden.island.lanes")
local World = require("engine.world")
local terrain = Game.layout.terrain
local abs = math.abs

local function point(s, side, front)
    local a = math.rad(s.yaw)
    return s.x + math.cos(a)*side + math.sin(a)*front, s.z - math.sin(a)*side + math.cos(a)*front
end

-- A conservative axis-aligned envelope keeps even rotated footprints out of reserved plots.
local function box(s)
    local a = math.rad(s.yaw)
    local u, v = abs(math.sin(a)), abs(math.cos(a))
    local x, z = point(s, 0, -s.d/2)
    return {x = x, z = z, w = v*s.w + u*s.d, d = v*s.d + u*s.w}
end

local function clear(a, b)
    return abs(a.x-b.x)*2 > a.w+b.w or abs(a.z-b.z)*2 > a.d+b.d
end

local function shell(rect)
    for _, b in ipairs(Buildings) do
        if abs(b.x-rect.x) < 0.01 and abs(b.z-rect.z) < 0.01
            and abs(b.w-rect.w) < 0.01 and abs(b.d-rect.d) < 0.01 then return b end
    end
end

-- Only sample the doorstep. Paths to the road and the future interior need a separate building test.
local function entrance(world, s)
    for _, offset in ipairs({-0.48, 0, 0.48}) do
        for n = 1, 16 do
            local x, z = point(s, offset, 0.6+n*0.275)
            assert(not world:blocked(x, z, Game.radius) and Lanes.nearest(x, z) >= 0.3, s.id .. " entrance")
        end
    end
end

local function site(world, s)
    local low, high, hits = math.huge, -math.huge, 0
    for side = -s.w/2, s.w/2 do
        for depth = 1, s.d do
            local x, z = point(s, side, -depth)
            assert(not terrain.blocked(x, z) and Lanes.nearest(x, z) >= 0, s.id .. " water or road")
            local y = terrain.height(x, z)
            low, high = math.min(low, y), math.max(high, y)
            if world:blocked(x, z, Game.radius) then hits = hits + 1 end
        end
    end
    return high - low, hits
end

return function(sites)
    local world, seen, boxes = World.new(Game.layout), {}, {}
    for _, s in ipairs(sites) do
        assert(s.slug:match("^[a-z][a-z0-9_]*$") and not Atlas.targets[s.slug], s.slug)
        assert(not seen[s.slug] and not boxes[s.id], s.id)
        local b = box(s)
        for _, plot in ipairs(Atlas.plots) do assert(clear(b, plot), s.id .. " overlaps " .. plot.id) end
        for id, other in pairs(boxes) do assert(clear(b, other), s.id .. " overlaps " .. id) end
        if s.kind ~= "Neubau" and s.kind ~= "Stollen" then
            local existing = assert(shell(b), s.id .. " missing shell")
            assert(existing.facing == (s.yaw == 0 and 1 or -1), s.id .. " orientation")
        else
            for _, building in ipairs(Buildings) do assert(clear(b, building), s.id .. " existing building") end
        end
        entrance(world, s)
        s.rise, s.hits = site(world, s)
        boxes[s.id], seen[s.slug] = b, true
    end
    print(("Checked %d thresholds and %d reserved plots at radius %.2f m"):format(#sites, #Atlas.plots, Game.radius))
end
