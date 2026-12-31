-- Stone loses pieces along its edges, paint and round columns do not. The faces between the edges stay as they are, and
-- the damage belongs to a place in the world, not to the view.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
if not window.backend then
    print("SKIP chipped | the reference renderer has no film")
    return
end
window.open(640, 480, "Chipped edges", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local grey = 0xb0a48c

local function solid(draw)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 200, 1, 200, 0x406080)
    draw(geometry)
    geometry:upload()
    return geometry
end

local function block(material)
    return solid(function(g) g:box(0, 0.6, 0, 1.6, 1.2, 1, material + grey) end)
end

-- The eye stands at x, y, z and looks north, up or down by the slope in its fourth value. The object stands beside the origin.
local function shot(geometry, chipped, eye, beside)
    eye = eye or {0, 1.7, 3}
    renderer:film({hdr = true, chipped = chipped})
    renderer:atmosphere(0.7, 0.6, 0.5, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginShadow(0, 0, 0.7, 0.6, 0.5, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye[1], eye[2], eye[3], eye[1], eye[2] + (eye[4] or -0.5), eye[3] - 1, 80, 0x8898a8, 0x8898a8, 100, 7000)
    renderer:draw(geometry, beside or 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Mark the pixels in which the effect shows.
local function damage(geometry, eye, beside)
    local before, after = shot(geometry, false, eye, beside), shot(geometry, true, eye, beside)
    local marks, count = {width = before.width, height = before.height}, 0
    for i = 2, #before.pixels, 4 do
        if math.abs(before.pixels:byte(i) - after.pixels:byte(i)) > 5 then
            marks[(i - 2) / 4], count = true, count + 1
        end
    end
    return count, marks, before
end

-- Every damaged pixel lies on the block, close to one of its edges.
local function nearEdges(marks, picture)
    local function own(x, y)
        local i = 4 * (y * picture.width + x)
        local r, _, b = picture.pixels:byte(i + 1, i + 3)
        return r > b
    end
    for i in pairs(marks) do
        if type(i) == "number" then assert(own(i % marks.width, math.floor(i / marks.width)), "The floor is damaged") end
    end
    for _, place in ipairs({{0.5, 0.62}, {0.4, 0.6}, {0.6, 0.65}}) do
        local x, y = math.floor(place[1] * marks.width), math.floor(place[2] * marks.height)
        for dy = -6, 6 do
            for dx = -6, 6 do assert(not marks[(y + dy) * marks.width + x + dx], "The middle of a face is damaged") end
        end
    end
end

local stone, marks, picture = damage(block(Materials.concrete))
local brick, planks = damage(block(Materials.brick)), damage(block(Materials.planks))
local paint = damage(block(0))
print(("chipped concrete %d, brick %d, planks %d, paint %d"):format(stone, brick, planks, paint))
assert(stone > 300 and brick > 300 and planks < 0.4 * stone, "Stone wears more than wood")
assert(paint == 0, "Paint has no chips")
nearEdges(marks, picture)

local ahead = {0, 1.7, 3, 0}
local pillar = damage(solid(function(g) g:box(0, 2, 0, 1, 4, 1, Materials.concrete + grey) end), ahead)
local column = damage(solid(function(g) g:tube(0, 0, 0, 0, 4, 0, 0.5, 0.5, 48, Materials.concrete + grey) end), ahead)
local far = damage(block(Materials.concrete), {0, 1.7, 40, -0.02})
print(("chipped square pillar %d, round column %d, block far away %d"):format(pillar, column, far))
assert(column < 0.2 * pillar, "The outline of a round column is no edge")
assert(far == 0, "Damage beyond its range")

-- Return the largest share of marks that the other picture has as well when it slides sideways.
local function common(marks, others, count)
    local best = 0
    for slide = -120, 120 do
        local same = 0
        for i in pairs(marks) do
            if type(i) == "number" and (others[i + slide] or others[i + slide + 1]) then same = same + 1 end
        end
        best = math.max(best, same / count)
    end
    return best
end
-- Seen level from the front, all edges are equally far away and slide alike.
local level = block(Materials.concrete)
local count, from = damage(level, {0, 0.9, 3, 0})
local _, beside = damage(level, {0.3, 0.9, 3, 0})
local _, elsewhere = damage(level, {5, 0.9, 3, 0}, 5)
local kept, other = common(from, beside, count), common(from, elsewhere, count)
print(("chipped seen from beside %.2f alike, another block %.2f of %d"):format(kept, other, count))
assert(count > 200 and kept > other + 0.25, "The damage does not stay at its place")

-- A thin crack between slabs hardly turns towards the eye, so its edge seems to be far away. It must not leave holes.
local slabs = solid(function(g)
    for i = -20, 20 do g:box(0.1 * i, 0.1, 0, 0.097, 0.2 + 0.004 * (i % 3), 40, Materials.concrete + grey) end
end)
local holes = 0
for step = 0, 5 do
    local seen = shot(slabs, true, {-2.6 + 0.4 * step, 1.2 + 0.1 * step, 6, -0.3})
    for i = 1, #seen.pixels, 4 do
        local r, g, b = seen.pixels:byte(i, i + 2)
        if r + g + b == 0 then holes = holes + 1 end
    end
end
print(("chipped cracks leave %d holes"):format(holes))
assert(holes == 0, "Black holes along the cracks")

-- Estimate the visible sky around the origin, as the game does while tiles stream in.
local function shade(geometry)
    window.begin()
    renderer:beginCover(0, 0, 0)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    window.finish()
    for _ = 1, 64 do
        window.begin()
        renderer:bakeSky()
        window.finish()
    end
end

-- A block below a wide roof, which the picture leaves out so that both blocks stand in the same light.
local function roofed(material)
    shade(solid(function(g)
        g:box(0, 3.5, 0, 40, 0.3, 40, grey)
        g:box(0, 0.6, 0, 1.6, 1.2, 1, material + grey)
    end))
    return damage(block(material))
end

local open, room = damage(block(Materials.plaster)), roofed(Materials.plaster)
local loggia = roofed(Materials.exterior(Materials.plaster))
print(("chipped plaster in the open %d, in a room %d, on a sheltered facade %d"):format(open, room, loggia))
assert(open > 100 and loggia > 100 and room == 0, "Only plaster in a room keeps crisp edges")
print("PASS chipped")
