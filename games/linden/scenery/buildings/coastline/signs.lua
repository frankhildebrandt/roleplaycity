local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Signs = {}
local names = {"Möwenpost", "Liek & Tau", "Teekontor", "Salzspeicher"}
local brass, ink = Joinery.brass, 0xffefbf
local fascia, blade = 3.529, 2.992

-- Hang the board from an outer pilaster, past the leading edge of the canopy.
local function bracket(w, b)
    local left = b.joinLeft or b.joinRight or b.seed%2 == 0
    return (left and -1 or 1) * (w/2-0.134)
end

function Signs.draw(k, p)
    local x = bracket(p.w, k.b)
    local z = p.d/2
    k:box(0, fascia, z+0.088, p.w-0.09, 0.755, 0.357, p.paint)
    k:box(0, fascia+0.358, z+0.219, p.w+0.112, 0.098, 0.258, Joinery.white)
    k:box(0, fascia-0.338, z+0.237, p.w-0.064, 0.057, 0.162, brass)
    k:box(x, 3.393, z+1.19, 0.081, 0.077, 2.031, k.iron)
    k:box(x, blade, z+1.485, 0.114, 0.581, 1.256, brass)
    k:box(x, blade, z+1.485, 0.164, 0.492, 1.161, p.paint)
    for s = -1, 1, 2 do
        k:box(x, 3.328, z+1.485+s*0.47, 0.041, 0.183, 0.046, k.iron)
    end
    if k.detail > 0 then return end
    k:tube(x,3.396,z+2.142, x,3.396,z+2.251, 0.086,0.043,7, brass)
    k:tube(x,2.822,z+0.194, x,3.379,z+0.838, 0.032,0.032,5, k.iron)
    for s = -1, 1, 2 do
        k:box(s*(p.w/2-0.38), fascia, z+0.276, 0.16, 0.16, 0.064, brass, math.pi/4)
    end
end

-- Measure in ems so that the same name fits Georgia, DejaVu and the fallback typeface.
function Signs.label(fonts, b, x, z)
    if b.kind ~= "frontage" and b.kind ~= "terrace" then return end
    local w, d = Frame.size(b)
    local title = b.name
    if not title or title == "" then title = names[b.seed % #names + 1] end
    local font = fonts.serif
    local yaw = (b.yaw == 90 and math.pi/2 or 0) + (b.facing == 1 and 0 or math.pi)
    local s, c = math.sin(yaw), math.cos(yaw)
    local size = math.min(0.567, (w-1.28) / font:width(title, 1, 0.065))
    local front = d/2+0.304
    font:sign(title, x+s*front, b.y+fascia, z+c*front, size, yaw, ink, 0.065)
    local at = bracket(w, b)
    local distance = d/2+1.485
    local small = math.min(0.27, 1.079 / font:width(title, 1, 0.017))
    for side = -1, 1, 2 do
        local u = at+side*0.111
        font:sign(title, x+c*u+s*distance, b.y+blade, z-s*u+c*distance, small, yaw+side*math.pi/2, ink, 0.017)
    end
end

return Signs
