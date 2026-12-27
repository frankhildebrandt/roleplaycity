local Atlas = require("games.linden.island.atlas")
local Style = require("games.linden.map.style")
local shore = require("games.linden.map.shore")
local bounds = Atlas.bounds
local step = 110
local bands

local function shade(height, ground)
    if ground == "sea" then return Style.sea end
    if ground == "town" then return 0x9b9180 end
    if height > 400 then return 0xcac6ac end
    if height > 300 then return 0xa39e86 end
    if height > 225 or ground == "rock" then return 0x858776 end
    if ground == "forest" then return height > 95 and 0x345d50 or 0x40705b end
    if ground == "field" then return 0x969e67 end
    return height > 70 and 0x607d61 or 0x789165
end

local function edge(row, other, i)
    if other[i - 1] == row[i] then return -step / 2 end
    if other[i] == row[i - 1] then return step / 2 end
    return 0
end

-- Each run reaches halfway to its neighbours, tapering where a colour ends.
local function halfStrip(row, other, z, delta)
    local first = 1
    while first <= #row do
        local color, last = row[first], first
        while row[last + 1] == color do last = last + 1 end
        if color ~= Style.sea then
            local left = bounds.left + (first - 1.5) * step
            local right = bounds.left + (last - 0.5) * step
            bands[#bands + 1] = {
                left, right, z, left + edge(row, other, first), right + edge(row, other, last + 1), z + delta, color,
            }
        end
        first = last + 1
    end
end

-- Sample the island only on first use. The strips stay in world coordinates through resizes.
local function build()
    local Terrain = require("games.linden.island.terrain")
    bands = {}
    local previous
    for z = bounds.top, bounds.bottom + step, step do
        local row = {}
        for x = bounds.left, bounds.right + step, step do
            row[#row + 1] = shade(Terrain.sample(x, z))
        end
        if previous then
            halfStrip(previous, row, z - step, step / 2)
            halfStrip(row, previous, z, -step / 2)
        end
        previous = row
    end
end

local function draw(layout)
    if not bands then build() end
    local ox, oy, s = layout.ox, layout.oy, layout.scale
    for _, band in ipairs(bands) do
        local y = oy + band[3] * s
        if y >= -step * s and y <= layout.h + step * s then
            local a, b = ox + band[1] * s, ox + band[2] * s
            local c, d, v = ox + band[4] * s, ox + band[5] * s, oy + band[6] * s
            if a <= layout.stage + step * s and b >= -step * s then
                overlay.triangle(a, y, b, y, c, v, band[7])
                if c < d then overlay.triangle(c, v, b, y, d, v, band[7]) end
            end
        end
    end
    shore(layout, step)
end

return draw
