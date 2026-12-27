local Frame = require("games.linden.devices.frame")
local Plots = require("games.linden.scenery.plots")
local plots = require("games.linden.island.atlas").plots
local fonts = require("engine.client.fonts").new()

-- Exercise the same moving, distant camera positions as the rendered sign regression.
for _, plot in ipairs({plots[8], plots[1]}) do
    plot.y = 0
    local cell = {x = plot.x, z = plot.z + plot.d / 2}
    for _, distance in ipairs({4, -4, 24, -24}) do
        for i = 0, 7 do
            local shift = i * 0.000179
            local z = cell.z + distance + shift
            overlay.beginSigns(cell.x - distance * 0.24 + shift, 1.75 + shift, z)
            Plots.label(fonts, cell, plot)
            overlay.endSigns()
            signPlanes(cell.z, z)
        end
    end
end

-- Use the submitted button geometry as the source of mouse positions for the real hit test.
local function device(kind, w, h)
    window = {size = function() return w, h end}
    local x, y = 0, 0
    input = {position = function() return x, y end}
    local frame = Frame.new(fonts, kind)
    frame.time = "09:15"
    frame:begin()
    frame:clip(25, 70, 120, 35)
    frame:button("book", "Öffnen", 25, 70, 120, 35)
    local left, top, right, bottom = buttonBounds()
    x, y = (left + right) / 2, (top + bottom) / 2
    assert(frame:hit() == "book")
    x = left - 0.1
    assert(frame:hit() == nil)
    x = right - 0.1
    assert(frame:hit() == "book")
    x, y = (left + right) / 2, bottom + 0.1
    assert(frame:hit() == nil)
    overlay.unclip()
    frame:finish()
end

for _, kind in ipairs({"phone", "tablet"}) do
    device(kind, 560, 420)
    device(kind, 1240, 780)
    device(kind, 2560, 1440)
end
