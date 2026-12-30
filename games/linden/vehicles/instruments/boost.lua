local Setup = require("games.linden.vehicles.dynamics.setup")
local label = require("games.linden.ui.panel").label
local height, width, empty = 30, 178, 0x3f5960
local Boost = {}

local function bar(x, w, share, color)
    overlay.rect(x, -11, w, 7, 1.5, empty)
    if share > 0.01 then overlay.rect(x, -11, w * math.min(1, share), 7, 1.5, color) end
end

-- What the parts of the workshop add: the pressure of a charger and the content of the bottles. The bottles turn bright
-- while they are open.
local function fitted(car)
    local parts, rows = Setup.read(car).parts, {}
    if parts.boost > 0 then rows[#rows + 1] = {"Ladedruck", car.boost or 0, 0xffcf8f} end
    if parts.watts > 0 then rows[#rows + 1] = {"NOS", car.nitro or 0, car.burning and 0xe4f6ff or 0x69b7ff} end
    return rows
end

-- A strip on top of the housing. Returns the new upper edge, unchanged for a car without such parts.
function Boost.draw(font, car, top)
    if car.spec.cycle then return top end
    local rows = fitted(car)
    if #rows == 0 then return top end
    overlay.rect(-width, top - height - 6, width, height, 9, 0xf811232a)
    overlay.push(12 - width, top - 6, 1)
    local w = (width - 24 - 12 * (#rows - 1)) / #rows
    for i, row in ipairs(rows) do
        local x = (i - 1) * (w + 12)
        label(font, row[1], x, -20, 14, 0xb2c5c6, w)
        bar(x, w, row[2], row[3])
    end
    overlay.pop()
    return top - height - 6
end

return Boost
