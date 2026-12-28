local Trees = require("games.linden.scenery.nature.trees")
local Species = require("games.linden.scenery.nature.species")
local Model = require("games.linden.scenery.nature.model")
local original = Model.draw
local cached = false

-- Both visits use the same generator, seeds, geometry calls and buffers. Only caching differs.
function Model.draw(g, x, y, z, h, flex, key, ...)
    return original(g, x, y, z, h, flex, cached and key or 0, ...)
end

local function grove(useCache, round)
    cached = useCache
    local start, count = os.clock(), 0
    for _, kind in ipairs({"fir", "broadleaf"}) do
        for detail = 0, 2 do
            local g = Geometry.new()
            for variant, form in pairs(Species.forms[kind]) do
                local tree = {variant = variant, h = form.height * (1 + round / 32), yaw = variant + round}
                Trees[kind](g, variant - 10, round, 3, tree, detail)
            end
            count = count + g:triangles()
        end
    end
    return count, os.clock() - start
end

Geometry.clearPlants()
local total = grove(false, 1)
assert(total > 10000 and grove(true, 1) == total)
local plain, warm = {}, {}
for i = 1, 7 do
    local a, b = grove(i % 2 == 0, i)
    local c, d = grove(i % 2 ~= 0, i)
    assert(a == total and c == total)
    plain[i], warm[i] = i % 2 == 0 and d or b, i % 2 == 0 and b or d
    collectgarbage("collect")
end
table.sort(plain)
table.sort(warm)
Model.draw = original
Geometry.clearPlants()
print(("162 plants, %d triangles, median CPU Lua %.3f ms / cached %.3f ms"):format(
    total, 1000 * plain[4], 1000 * warm[4]))
local g = Geometry.new()
assert(not g:plant(1, 2, 3, 5, 1, 24, .6))
g:triangle(1, 2, 3, 2, 4, 5, 1, 3, 3, 0x228844)
g:still()
assert(g:plant(3, 9, 8, 7, .8, 24, -1.3))
g:still()
assert(g:triangles() == 2)
Geometry.clearPlants()

-- Compare identical patches at the Lua/native boundary, without creating a graphics context.
local reference = require("tests.ground_cover")
local function undergrowth(build)
    local mesh = Geometry.new()
    local colors = {0x2c112233, 0x2c222222, 0x2c334455, 0x2c445566}
    local before = os.clock()
    for i = 1, 512 do
        local x, y, z, seed = i % 21 - 10, i / 1024, i % 31 - 15, i / 512
        mesh:plant(x, y, z, .6, 4)
        build.grass(mesh, x, y, z, seed, .6, 10, unpack(colors))
        mesh:still()
        mesh:plant(x, y, z, .4, 2.5)
        build.fern(mesh, x, y, z, seed, .4, unpack(colors))
        mesh:still()
    end
    assert(mesh:triangles() == 512 * (20 + 72))
    return (os.clock() - before) * 1000
end

local lua, native = {}, {}
for i = 1, 7 do
    if i % 2 == 0 then native[i], lua[i] = undergrowth(Geometry), undergrowth(reference)
    else lua[i], native[i] = undergrowth(reference), undergrowth(Geometry) end
    collectgarbage("collect")
end
table.sort(lua)
table.sort(native)
print(("1024 plants, 47104 triangles, median CPU Lua %.3f ms / native %.3f ms"):format(lua[4], native[4]))
