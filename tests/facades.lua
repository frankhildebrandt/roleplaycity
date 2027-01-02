local Buildings = require("games.linden.scenery.buildings")
local Kit = require("games.linden.scenery.buildings.kit")
local design = require("games.linden.scenery.buildings.block.design")
local plans = require("games.linden.island.buildings")
local facade = require("games.linden.scenery.facade")
local yardside = require("games.linden.scenery.yardside")
local store = require("games.linden.scenery.shop")
local layout = require("games.linden.layout")
local world = require("engine.world").new(layout)
local abs, min, max = math.abs, math.min, math.max
local epsilon = 1e-5

-- Each wall must cover its full elevation once, including the openings.
local function walls(b, detail, w, d, eave)
    local area, colors = 0, {}
    local g = {}
    function g:box(x, y, z, width, h, deep)
        local porch = abs(x - b.x) - width / 2 > w / 2 or abs(z - b.z) - deep / 2 > d / 2
        assert(porch or y - h / 2 >= b.y + eave - 0.5, "Solid backing behind distant windows")
    end
    function g:triangle(x, y, z, u, v, t, p, q, r, color)
        if min(y, v, q) >= b.y + eave - epsilon then return end
        local nx = (v - y) * (r - z) - (t - z) * (q - y)
        local nz = (u - x) * (q - y) - (v - y) * (p - x)
        local side = abs(nx) > epsilon
        local depth = side and x - b.x or z - b.z
        assert(abs(abs(depth) - (side and w or d) / 2) < epsilon, "Detached facade panel")
        local normal = side and nx or nz
        assert(normal * depth > 0, "Inward facing wall")
        area = area + abs(normal) / 2
        colors[color % 0x1000000] = true
    end
    Buildings.draw(g, b, detail)
    assert(abs(area - 2 * (w + d) * (eave + 1.5)) < epsilon, "Gap or overlap in facade")
    assert(colors[Kit.glass % 0x1000000], "Missing glazing")
    if b.kind == "block" then assert(colors[design(b).door], "Missing entrance") end
end

for _, b in ipairs(plans) do
    if b.kind == "block" then
        local eave = b.h - (b.seed % 3 == 0 and 1.6 or 3.2)
        for detail = 2, 3 do walls(b, detail, b.w * 0.92, b.d * 0.87, eave) end
    elseif b.kind == "house" or b.kind == "chalet" then
        for detail = 2, 3 do walls(b, detail, b.w * 0.88, b.d * 0.8, b.h * 0.63) end
    elseif b.kind == "terminal" then
        walls(b, 2, b.w * 0.94, b.d * 0.71, b.h * 0.63)
    end
end

local function checkFace(planes, key, box, u, v)
    local faces = planes[key] or {}
    for _, other in ipairs(faces) do
        if other.color ~= box.color then
            local dx = (box.size[u] + other.size[u]) / 2 - abs(box.center[u] - other.center[u])
            local dy = (box.size[v] + other.size[v]) / 2 - abs(box.center[v] - other.center[v])
            assert(min(dx, dy) < epsilon, "Overlapping faces at " .. key)
        end
    end
    faces[#faces + 1] = box
    planes[key] = faces
end

-- Group outward box faces in their local frame, including the pitched awnings.
local function quay(cell, detail)
    local planes = {}
    local function ignore() end
    local g = {oval = ignore, tube = ignore, joint = ignore, hem = ignore, vertexCount = function() return 0 end}
    function g:plant()
        assert(not self.foliage)
        self.foliage = true
    end
    function g:still()
        assert(self.foliage)
        self.foliage = false
    end
    local area, floors, windows = 0, 0, false
    function g:triangle(x, y, z, u, v, t, p, q, r)
        if not windows or self.foliage or z ~= t or z ~= r then return end
        local normal = (u - x) * (q - y) - (v - y) * (p - x)
        assert(z * normal > 0, "Inward facing quay window")
        area = area + abs(normal) / 2
    end
    function g:box(x, y, z, w, h, d, color, yaw, pitch, roll)
        self.bottom = min(self.bottom, y - h / 2)
        if (yaw or 0) ~= 0 or (roll or 0) ~= 0 then return end
        local c, s = math.cos(pitch or 0), math.sin(pitch or 0)
        local box = {center = {x, y*c + z*s, z*c - y*s}, size = {w, h, d}, color = color}
        for axis = 1, 3 do
            local u, v = axis % 3 + 1, (axis + 1) % 3 + 1
            local buried = axis == 2 and not pitch and y - h / 2 <= 0
            for sign = buried and 1 or -1, 1, 2 do
                local depth = box.center[axis] + sign * box.size[axis] / 2
                local key = string.format("%s/%d/%g/%.5f", cell.name, axis * sign, pitch or 0, depth)
                checkFace(planes, key, box, u, v)
            end
        end
    end
    for _, shop in ipairs(cell.shops) do
        g.bottom = math.huge
        windows = true
        facade(g, shop, cell, detail)
        windows = false
        floors = floors + 2 + (cell.seed + shop.index) % 3
        if shop.fitted then
            local cafe = layout.objects.library.cafe_linde.bounds
            assert(abs(g.bottom - cafe.y - cafe.h / 2) < epsilon, "Facade must meet the imported cafe")
        else
            store(g, shop, detail)
            assert(not g.foliage)
        end
        yardside(g, shop, cell.seed + shop.index, detail)
    end
    local pane, flat = 1.36 * 1.93, 1.6 * 2.18
    local expected = ({[0] = 2 * pane, pane + flat, flat})[detail]
    assert(abs(area - floors * 5 * expected) < epsilon, "Incomplete quay windows")
end

for i = -1, 0 do
    for detail = 0, 2 do quay(world.grid:get(i, 0), detail) end
end
