local Scenery = require("games.linden.scenery")

-- Project the maximum reach from lamps.cpp onto the street. This bounds every vertical layer.
local function peak(lights, size, edge)
    local cells, maximum = {}, 0
    local function gap(x, i) return math.max(i*size-x, x-(i+1)*size, 0)^2 end
    for _, lamp in pairs(lights) do
        local r = lamp.radius * (lamp.open and 2.7 or 1.9)
        local x, z = lamp.x, lamp.z
        for i = math.floor((x-r)/size), math.floor((x+r)/size) do
            for j = math.floor((z-r)/size), math.floor((z+r)/size) do
                local seen = not edge or lamp.open or edge(x-i*size, z-j*size)
                if seen and gap(x, i) + gap(z, j) <= r*r then
                    local at = i .. "/" .. j
                    cells[at] = (cells[at] or 0) + 1
                    maximum = math.max(maximum, cells[at])
                    assert(maximum <= 16, ("Crowded %d m cell %s"):format(size, at))
                end
            end
        end
    end
    return maximum
end

-- At street level the 16 m grid starts outside the 128 m half-width of the fine grid.
-- A coarse cell can overlap the fine grid by 12 m plus 2 m of rounding. Rooms are
-- selected out to 118 m, so only the first 4 m past the facing edge can still own one.
local edges = {
    function(x, z) return x <= 4 end,
    function(x, z) return x >= 12 end,
    function(x, z) return z <= 4 end,
    function(x, z) return z >= 12 end,
}

-- Include the rooms behind the market kiosk and approach the square from all four sides.
local function centre(world)
    local tiles, lights, renderer = {}, {}, {}
    for x = -96, 96, 48 do
        for z = -96, 96, 48 do tiles[#tiles+1] = {cell = world.grid:at(x,z)} end
    end
    function renderer:light(x, _, z, radius, rgb, power, open)
        lights[#lights+1] = {x=x, z=z, radius=radius, open=open}
    end
    Scenery.lights(renderer, tiles, {lamps = 1})
    local far = 0
    for _, edge in ipairs(edges) do far = math.max(far, peak(lights, 16, edge)) end
    return peak(lights, 4), far
end

return function(world, night)
    print(("Street light budgets: %d / %d in 4 m / 16 m cells"):format(peak(night, 4), peak(night, 16)))
    print(("Market and quay with rooms at street level: %d / %d in active 4 m / 16 m cells"):format(centre(world)))
end
