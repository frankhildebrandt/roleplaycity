local M = require("games.linden.scenery.materials")
-- Expressways follow no grid. Their asphalt counts the metres from the divider, or from the middle of a ramp, in blue
-- instead of a colour. Keep the codes in step with shaders/highway.glsl.
local Asphalt = {plain=M.road+0x4f4e4c}
local width = 20.4
local codes = {deck=M.road, ramp=M.road+0x1000}

-- Colour a triangle whose corners lie this far from the middle of a "deck" or "ramp".
function Asphalt.tint(k,way,a,b,c)
    if not (k.g and k.g.vertexColors) then return Asphalt.plain end
    local function code(from) return codes[way]+math.floor(255*(0.5+from/width)+0.5) end
    return k.g:vertexColors(code(a),code(b),code(c))
end

-- Both halves of a strip between two distances, cornered like those of Line.tints.
function Asphalt.tints(k,way,low,high)
    return Asphalt.tint(k,way,low,high,high),Asphalt.tint(k,way,low,high,low)
end

return Asphalt
