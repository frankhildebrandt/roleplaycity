package.path = "./?.lua;./?/init.lua"

local function checkBinding()
    -- A gradient after an existing triangle. Rotate around Y, then translate, without touching the source.
    local source, target, expected = Geometry.new(), Geometry.new(), Geometry.new()
    local palette = {0x3d112233, 0x3d445566, 0x3d778899}
    local function face(g, paint) g:triangle(0,0,0, 1,0,0, 0,1,0, paint) end
    face(source, 1)
    face(source, source:vertexColors(1,2,3))
    face(target, 0x884433)
    face(expected, 0x884433)
    target:joint(0,0,0, 1,2,0.5)
    expected:joint(0,0,0, 1,2,0.5)
    target:stamp(source, 3, 4, -2, math.pi/2, palette, 1, 2)
    expected:triangle(3,4,-2, 3,4,-3, 3,5,-2, expected:vertexColors(unpack(palette)))
    target:stamp(source, 0,0,0,0, {0, 0xffffff, 0xffffffff})
    face(expected, 0)
    face(expected, expected:vertexColors(0, 0xffffff, 0xffffffff))
    target:stamp(source, 0,0,0,0, palette, 2, 2)
    compare(expected, target)

    -- The second triangle can fail after a perfectly valid first one. No partial copies.
    local function reject(model, colors, ...)
        assert(not pcall(target.stamp, target, model, 0,0,0,0, colors, ...))
        compare(expected, target)
    end
    for _, bad in ipairs({{}, {1,2}, {1,2,0x3d000003}, {1,-1,3}, {1,2,3.5}, {1,2,0/0}, {1,2,2^32}, {1,2,"3"}}) do
        reject(source, bad)
    end
    for _, range in ipairs({{0}, {0,1,2}, {-1,1}, {1,0}, {0,3}, {0,1.5}, {false,2}, {1,math.huge}}) do
        reject(source, palette, unpack(range))
    end
    for _, slot in ipairs({0, 256, 0x3d000001}) do
        local model = Geometry.new()
        face(model, slot)
        reject(model, palette)
    end
    local full, last = {}, Geometry.new()
    for i = 1, 255 do full[i] = i end
    face(last, 255)
    target:stamp(last, 0,0,0,0, full)
    face(expected, 255)
    compare(expected, target)
    full[256] = 256
    reject(last, full)
    assert(not pcall(source.stamp, source, source, 0,0,0,0, palette) and source:triangles() == 2)
    for _, invalid in ipairs({0/0, math.huge, 1e100}) do
        assert(not pcall(target.stamp, target, source, invalid,0,0,0, palette))
    end
    assert(not pcall(target.stamp, target, source, 0,0,0,0/0, palette))
    source:flag(0, 0, 0)
    reject(source, palette)
end

if not benchmark then checkBinding() end

local Frame = require("games.linden.scenery.city.frame")
local Furniture = require("games.linden.klint.furniture")
local world = require("engine.world").new(require("games.linden.layout"))
local stamp, smooth = Geometry.stamp, Geometry.smooth
local forms, copies, spent, largest = {}, 0, 0, 0
local function place(g, model, ...)
    forms[model] = true
    copies = copies+1
    stamp(g, model, ...)
end
function Geometry:smooth(degrees, first)
    largest = math.max(largest, self:triangles() - (first or 0))
    local start = os.clock()
    smooth(self, degrees, first)
    spent = spent + os.clock() - start
end

local function fixtures(cell)
    local items = {}
    for _, item in ipairs(cell.furniture or {}) do
        if item.kind == "bike" or item.kind == "cycles" or item.kind == "locks" then
            items[#items+1] = item
        end
    end
    return items
end

-- Both paths use the same generator, placements, native triangles and smoothing implementation.
local function build(cell, items, level, cached)
    Geometry.stamp = cached and place or false
    local g = Geometry.new()
    copies, spent, largest = 0, 0, 0
    local wall, cpu = now(), os.clock()
    if items then
        for _, item in ipairs(items) do item.model.draw(Frame.new(g, cell, item, level), item) end
    else
        Furniture.draw(g, cell, level)
    end
    return g, (os.clock()-cpu)*1000, (now()-wall)*1000, spent*1000
end

local function check(cell, items, level)
    local reference = build(cell, items, level, false)
    local actual = build(cell, items, level, true)
    assert((copies > 0) == (level < 2) and (actual:triangles() > 0) == (level < 2))
    local distance, normal = compare(reference, actual)
    return distance, normal, actual:vertexCount()
end

local east, mason = world.grid:at(240,11856), world.grid:at(336,11664)
if benchmark then
    local cell = benchmark == "mason" and mason or east
    require("tests.geometry_stamp_bench")(build, cell, fixtures(cell))
end
for _, cell in ipairs({east, mason}) do
    local items = fixtures(cell)
    assert(#items == (cell == east and 2 or 4))
    for level = 0, 2 do check(cell, items, level) end

    -- Mixed surfaces in one cell. Fallen furniture must disappear without changing its colliders.
    local solids = #cell.solids
    local all = build(cell, nil, 0, true)
    local reference = build(cell, nil, 0, false)
    compare(reference, all)
    for _, item in ipairs(items) do item.fallen = true end
    local hidden = build(cell, nil, 0, true)
    for _, item in ipairs(items) do item.fallen = nil end
    assert(hidden:triangles() + build(cell, items, 0, true):triangles() == all:triangles())
    assert(#cell.solids == solids)
end

-- Once both tyre variants exist, neither a new paint nor a new heading may rebuild the frame.
local function count()
    local n, bytes = 0, 0
    for model in pairs(forms) do
        assert(model:bytes() == 0)
        n, bytes = n+1, bytes+storage(model)
    end
    return n, bytes
end
local n, bytes = count()
assert(n <= 8)
local item = {model = require("games.linden.scenery.city.fixtures").bike, x = 0, y = 0, z = 0}
for seed = -1, 14 do
    item.seed, item.yaw = seed, seed*0.37
    check({x = 0, z = 0}, {item}, 0)
    assert(copies == 1 and largest < 100 and count() == n)
end

local bounds = require("games.linden.klint.plan").bounds
local sites, vertices, distance, normal, cells = 0, 0, 0, 0, 0
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(tile)
    local items = fixtures(tile)
    if #items == 0 then return end
    sites, cells = sites+#items, cells+1
    for detail = 0, 2 do
        local d, n, v = check(tile, items, detail)
        vertices, distance, normal = vertices+v, math.max(d, distance), math.max(n, normal)
    end
    if cells%8 == 0 then collectgarbage("collect") end
end)
print(("%d sites in %d cells | %d vertices | max position %.9g m, normal %.9g"):format(
    sites, cells, vertices, distance, normal))
assert(count() == n)
print(("PASS geometry stamp | %d forms, %d bytes reserved"):format(n, bytes))
