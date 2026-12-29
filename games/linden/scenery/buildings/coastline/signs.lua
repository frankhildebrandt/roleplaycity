local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Prints = require("games.linden.scenery.prints")
local stores = require("games.linden.brands.stores")
local Signs = {}
local fascia, blade = 3.529, 2.985

-- Suspend only the enamel mark from a pilaster, leaving the full name on the fascia.
local function bracket(w, b)
    local left = not b.joinLeft and (b.joinRight or b.seed%2 == 0)
    return (left and -1 or 1) * (w/2-0.186)
end

function Signs.draw(k, p)
    local b = k.b
    if not b.name or b.name == "" then return end
    local brand = stores[b.name]
    local z = p.d/2
    local trim = brand and brand.accent or Joinery.white
    k:box(0, fascia, z+0.088, p.w-0.09, 0.755, 0.357, p.paint)
    k:box(0, fascia+0.358, z+0.219, p.w+0.112, 0.098, 0.258, Joinery.white)
    k:box(0, fascia-0.338, z+0.237, p.w-0.064, 0.043, 0.162, trim)
    if not brand then return end
    local x = bracket(p.w, b)
    k:box(x,3.513,z+0.925, 0.072,0.071,1.59,k.iron)
    k:box(x,blade,z+1.307, 0.094,0.794,0.794,trim)
    for s = -1, 1, 2 do
        k:box(x,3.432,z+1.307+s*0.244, 0.037,0.174,0.042,k.iron)
    end
    if k.detail > 0 then return end
    k:tube(x,3.513,z+1.72, x,3.513,z+1.774, 0.054,0.036,7, Joinery.brass)
    k:tube(x,2.822,z+0.194, x,3.489,z+0.838, 0.028,0.028,5, k.iron)
end

-- Measure in ems to keep lettering inside the frame with every system typeface.
function Signs.label(fonts, b, x, z)
    if b.kind ~= "frontage" and b.kind ~= "terrace" then return end
    local title = b.name
    if not title or title == "" then return end
    local w, d = Frame.size(b)
    local brand = stores[title]
    local face = brand and brand.face or (b.seed%5 == 0 and "bold" or "serif")
    local font = fonts[face]
    local yaw = (b.yaw == 90 and math.pi/2 or 0) + (b.facing == 1 and 0 or math.pi)
    local s, c = math.sin(yaw), math.cos(yaw)
    local tracking = face == "bold" and 0.042 or 0.012
    local size = math.min(brand and 0.49 or 0.405, (w-1.08) / font:width(title, 1, tracking))
    local front = d/2+0.299
    font:sign(title, x+s*front, b.y+fascia, z+c*front, size, yaw, 0xfff0cf, tracking)
    if not brand then return end
    local at, distance = bracket(w, b), d/2+1.307
    for side = -1, 1, 2 do
        local u = at+side*0.06
        Prints.mark(fonts, brand.tile, x+c*u+s*distance, b.y+blade, z-s*u+c*distance,
                    0.716, yaw+side*math.pi/2)
    end
end

return Signs
