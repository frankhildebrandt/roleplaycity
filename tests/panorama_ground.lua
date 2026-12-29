local Canopy = require("games.linden.scenery.nature.canopy")
local Island = require("games.linden.island")
local surface = require("games.linden.scenery.patch_height")
local roads = require("games.linden.scenery.distant_roads")

-- An object and its silhouette must have the same trunk at either side of the streaming boundary.
local function trees()
    local trunks, total = {}, 0
    local patch = {x = -2952, z = -2712, size = 96, full = true}
    local objects = {clear = function(_, x) return x < -2880 end}
    local function trunk(_, x, y, z, _, _, _, _, _, _, color)
        if color == 0x584b3c then
            assert(y == -0.65 and x < -2880)
            trunks[x] = z
        end
    end
    Canopy.edge({tube = trunk}, patch, objects, function() return 0 end)
    for i = -61, -60 do
        for j = -56, -55 do
            local tile = {i = i, j = j, x = i * 48, z = j * 48, solids = {}}
            Island.populate(tile, objects)
            for _, item in ipairs(tile.nature) do
                if item.species then
                    assert(trunks[item.x] == item.z)
                    trunks[item.x], total = nil, total + 1
                end
            end
        end
    end
    assert(total > 4 and not next(trunks))
end

-- A straight stretch of Kapstraße crosses several cells, including their sloping diagonals.
local function road(step)
    local p = {x = -984, z = -6600, size = 96}
    local n, beds = p.size / step + 1, {}
    for i = 1, n*n do beds[i] = math.sin(i*1.7)*25 end
    local height = surface(p, beds, n, step)
    local function check(x, y, z)
        assert(x >= p.x and x <= p.x+p.size and z >= p.z and z <= p.z+p.size)
        assert(math.abs(height(x,z) + 0.05 - y) < 1e-6)
    end
    local area = 0
    local function triangle(_, x, y, z, u, v, w, a, b, c)
        check(x,y,z)
        check(u,v,w)
        check(a,b,c)
        check((x+u+a)/3, (y+v+b)/3, (z+w+c)/3)
        local double = (w-z)*(a-x) - (u-x)*(c-z)
        assert(double > 0)
        area = area + double/2
    end
    roads({triangle = triangle}, p, height, step)
    assert(area > 8 * 60 and area < 8 * 160)
end

trees()
for _, step in ipairs({6, 12, 24, 48}) do road(step) end
