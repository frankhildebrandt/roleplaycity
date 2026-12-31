-- The shadow of a board is sharp close to the board and gets softer the farther away it hangs. Its edge runs evenly
-- from light to dark, and nothing shows where one shadow layer takes over from the next.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
if not window.backend then
    print("SKIP penumbra | the reference renderer has no film")
    return
end
local referenceWidth = 640
window.open(referenceWidth, 480, "Soft shadows", true)
window.limit(0)
local renderer = Renderer.new(2048, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local above, fov = 10, 60
local viewHeight = 2 * above * math.tan(math.rad(fov / 2))

-- The sun stands at 45 degrees, so the edge of every board falls on the middle of the picture.
local function scene(height)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 200, 1, 200, 0x9a9a9a)
    geometry:box(height + 10, height + 0.05, 0, 20, 0.1, 120, 0x9a9a9a)
    geometry:upload()
    return geometry
end

-- Look straight down. The near shadow layer ends 20 m from its centre, which can be moved to bring that into view.
local function shot(geometry, soft, centre)
    renderer:film({penumbra = soft})
    renderer:atmosphere(1, 1, 0, 0, 0, 0, 0, 0)
    window.begin()
    for layer, span in ipairs({40, 150, 620}) do
        renderer:beginLayer(layer - 1, 0, 0, layer == 1 and centre or 0, 1, 1, 0, span)
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:endShadow()
    end
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, above, 0, 0, 0, -0.01, fov, 0x101828, 0x101828, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Mean brightness of every column in a band of rows, from light on the left to dark on the right.
local function profile(picture, top, bottom)
    local columns = {}
    for x = 1, picture.width do
        local sum = 0
        for y = top, bottom - 1 do sum = sum + picture.pixels:byte(4 * (y * picture.width + x - 1) + 2) end
        columns[x] = sum / (bottom - top)
    end
    return columns
end

-- The width in metres in which the light falls from 80 to 20 percent. It never grows again on the way.
local function edge(picture, top, bottom)
    -- Sample the same part of the picture at every pixel density. The camera's field of view is vertical.
    local scale = picture.width / referenceWidth
    local left, right = math.floor(60 * scale + 0.5), math.floor(345 * scale + 0.5)
    local columns = profile(picture, top, bottom)
    local light, dark = columns[left], columns[right]
    assert(light > 1.5 * dark, "The board casts no shadow")
    local first, last
    for x = left, right do
        local share = (columns[x] - dark) / (light - dark)
        if share < 0.8 and not first then first = x end
        if share > 0.2 then last = x end
        assert(columns[x] <= columns[x - 1] + 1.5, "The shadow has a ring")
    end
    return (last - first + 1) * viewHeight / picture.height, light, dark
end

local function measure(height, soft)
    local picture = shot(scene(height), soft, 0)
    return edge(picture, 0, picture.height)
end

local before
for _, height in ipairs({0.8, 8, 20}) do
    local hard, light, dark = measure(height, false)
    local soft, sameLight, sameDark = measure(height, true)
    print(("edge of a board at %.1f m: %.3f m hard, %.3f m soft"):format(height, hard, soft))
    assert(math.abs(light - sameLight) < 1 and math.abs(dark - sameDark) < 1, "Light or shade has changed")
    if height < 1 then assert(math.abs(soft - hard) < 0.03, "The shadow is soft right below the board") end
    if before then assert(soft > 1.6 * before and soft > 1.5 * hard, "The shadow does not get softer") end
    before = soft
end

-- The border of the near layer crosses the picture from left to right. The edge keeps its place and width.
local picture = shot(scene(12), true, 18.5)
local widths, bands = {}, 12
for band = 0, bands - 1 do
    local top = math.floor(band * picture.height / bands)
    local bottom = math.floor((band + 1) * picture.height / bands)
    widths[#widths + 1] = edge(picture, top, bottom)
end
table.sort(widths)
print(("edge across two layers: %.3f to %.3f m"):format(widths[1], widths[#widths]))
assert(widths[#widths] < 1.35 * widths[1], "The next layer shows")
print("PASS penumbra")
