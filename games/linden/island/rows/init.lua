-- Each run has one continuous building line. Adjacent walls meet at the same coordinate
-- in both the collision grid and the skyline, even across a streaming tile boundary.
local plans = {}
local styles = {
    kontor = {span = 10, depth = 11, floors = 4, extra = 3},
    bay = {span = 8.8, depth = 9, floors = 3, extra = 3},
    gable = {span = 7.7, depth = 8, floors = 2, extra = 2},
    warehouse = {span = 12.5, depth = 12, floors = 3, extra = 2},
    coast = {span = 8.5, depth = 9, floors = 2, extra = 1},
    village = {span = 8, depth = 9, floors = 1, extra = 2},
    timber = {span = 9, depth = 9, floors = 2, extra = 1},
}

-- The compass direction points out of the front door. The interval always runs west to east
-- or north to south. A name in a lot replaces its ground floor with a shop.
local function row(style, side, front, lo, hi, names)
    local spec = styles[style]
    local turn = side == "W" or side == "E"
    local facing = (side == "W" or side == "N") and -1 or 1
    local right = turn and -facing or facing
    local depth = spec.depth
    local center = front - facing * depth/2
    local count = math.max(2, math.floor((hi - lo) / spec.span + 0.5))
    local start, previous = lo
    for i = 1, count do
        local seed = (front * 247 + lo * 41 + i * 139 + hi * 59) % 65521
        local stop = i == count and hi or lo + math.floor((hi - lo) * i / count + 0.5) + (seed % 5 - 2) / 4
        local u, width = (start + stop) / 2, stop - start
        local floors = spec.floors + math.floor(seed / 11) % spec.extra
        local house = {
            kind = "terrace", style = style, seed = seed, name = names and names[i],
            facing = facing, yaw = turn and 90 or 0, floors = floors,
            x = turn and center or u, z = turn and u or center,
            w = turn and depth or width, d = turn and width or depth,
            h = 4.2 + (floors - 1) * 3.05 + (style == "kontor" and 1.6 or 3.05),
            joinLeft = i - right >= 1 and i - right <= count,
            joinRight = i + right >= 1 and i + right <= count,
            adjoins = previous,
        }
        plans[#plans + 1] = house
        previous, start = house, stop
    end
end

require("games.linden.island.rows.city")(row)
require("games.linden.island.rows.port")(row)
require("games.linden.island.rows.villages")(row)
return plans
