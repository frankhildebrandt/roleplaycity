-- check3d marken <file>
-- Shows the signs of all car makers in relief, straight on and from the side.
local plaque = require("games.linden.vehicles.makers.plaque")
local signs = require("games.linden.vehicles.makers.signs")
local file = assert(arg[3], "Name the picture")
window.open(1600, 800, "Automarken", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local names = {}
for name in pairs(signs) do names[#names+1] = name end
table.sort(names)
local width, height = window.size()
local cell = width / #names

local function relief(name)
    local g = Geometry.new()
    plaque(name, 0.5, function(a, b, c, colour)
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], colour)
    end)
    g:smooth(38)
    g:upload()
    return g
end

window.begin()
overlay.clear(0x59666d)
renderer:atmosphere(0.32,0.68,-0.65, 0,0,0,0,0)
for i, name in ipairs(names) do
    local mesh = relief(name)
    for row, yaw in ipairs({math.pi, math.pi-0.6}) do
        local x, y = (i-0.5)*cell, (row-0.5)*height/2
        renderer:beginShadow(0,0, 0.47,0.77,-0.81, 1.5,0,3)
        renderer:draw(mesh, 0,0,0, yaw,0,0)
        renderer:endShadow()
        overlay.clip(math.floor(x-cell/2), math.floor(y-height/4), math.ceil(cell), math.ceil(height/2))
        renderer:studio(10.5, 0, 26, x, y, true, 0)
        renderer:draw(mesh, 0,0,0, yaw,0,0)
        renderer:finish()
        overlay.unclip()
    end
end
assert(window.screenshot(file))
window.finish()
print("PASS marken | " .. table.concat(names, ", "))
