require("games.linden")
local Fonts = require("engine.client.fonts")
local Plots = require("games.linden.scenery.plots")
local lots = require("games.linden.island.atlas").plots
local shader = require("engine.client.shader")

window.open(720, 480, "Beschilderung", true)
window.limit(0)
local fonts = Fonts.new()
local renderer = Renderer.new(256, shader)
local output = (arg[3] or "build") .. "/signs-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"

-- Measure the painted area across moving frames without depending on an OS-specific font raster.
local function lettering()
    local w, h = window.renderSize()
    assert(window.screenshot(output))
    window.finish()
    local file = assert(io.open(output, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(output))
    assert(#pixels == 4 * w * h)
    local count = 0
    for i = 1, #pixels, 4 do
        if pixels:byte(i) > 160 and pixels:byte(i + 2) > 90 then count = count + 1 end
    end
    return count
end

-- Keep the real B08 mesh, front and rear lettering and the long coordinates from the island.
local function at(plot, face, distance, occluded)
    local x, z = plot.x, plot.z + plot.d / 2
    local cell = {x = math.floor(x / 48 + 0.5) * 48, z = math.floor(z / 48 + 0.5) * 48}
    local g = Geometry.new()
    Plots.draw(g, cell, plot, 0)
    if occluded then g:box(x - cell.x, plot.y + 2, z - cell.z + 0.6 * face, 8, 5, 0.3, 0x112222) end
    g:upload()
    renderer:atmosphere(0.9, 1, 0.25, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginShadow(x, z, 0.9, 1, 0.25, 16, plot.y)
    renderer:endShadow()
    window.finish()
    local lowest, highest = math.huge, 0
    for i = 0, 7 do
        local shift = i * 0.000179
        local cx, cy = x - distance * 0.24 * face + shift, plot.y + 1.75 + shift
        local cz = z + distance * face + shift
        window.begin()
        renderer:begin(cx, cy, cz, x + shift, plot.y + 2.16 + shift, z + shift,
                       math.deg(2 * math.atan(2.4 / distance)), 0x001122, 0x112233, 0, 7000)
        renderer:draw(g, cell.x, 0, cell.z, 0, 0, 0)
        if renderer.submit then renderer:submit() end
        overlay.beginSigns(cx, cy, cz)
        Plots.label(fonts, cell, plot)
        overlay.endSigns()
        renderer:finish()
        local count = lettering()
        lowest, highest = math.min(lowest, count), math.max(highest, count)
    end
    print(plot.id, face, distance, lowest, highest)
    if occluded then
        assert(highest == 0, "Sign visible through an opaque wall")
    else
        assert(lowest > 500 and lowest > highest * 0.96, "Unstable letters on " .. plot.id)
    end
    return lowest
end

for _, plot in ipairs({lots[8], lots[1]}) do
    for _, face in ipairs({1, -1}) do
        local near = at(plot, face, 4)
        local far = at(plot, face, 24)
        assert(far > near * 0.88, "Distant text lost glyphs on " .. plot.id)
    end
end
at(lots[8], 1, 4, true)
print("PASS signs | both faces, two island regions, depth occlusion")
