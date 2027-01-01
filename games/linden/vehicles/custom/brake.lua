local Face = require("games.linden.vehicles.custom.face")
local Brake = {}
local steel, hat, iron, pad = 0x9aa2a6, 0x596167, 0x4a5157, 0x1b2023
local span = 0.44

-- The disc turns with the wheel. It fills three quarters of the room inside the rim.
function Brake.disc(w, bore)
    local r = 0.78*bore
    w:turn(24, {{0.005,r}, {0.035,r,hat}, {0.035,0.55*r,steel}, {0.06,0.5*r,hat}, {0.06,0,hat}})
end

-- The caliper hangs on the strut and keeps still while the wheel turns. It grips the top of the disc.
function Brake.caliper(g, radius, bore, colour)
    local w, r = Face.new(g, radius), 0.78*bore
    local low, high = 0.62*r, math.min(r+0.06, bore-0.045)
    colour = colour or iron
    w:turn(5, {{-0.02,high}, {0.055,high,colour}, {0.080,0.93*high,colour}, {0.080,low+0.03,colour}, {0.05,low,colour},
               {-0.02,low,pad}}, -span, span)
    for side = -1, 1, 2 do
        local a = side*span
        local p = {w.point(-0.02,high,a), w.point(0.055,high,a), w.point(0.080,0.93*high,a), w.point(0.080,low+0.03,a),
                   w.point(0.05,low,a), w.point(-0.02,low,a)}
        for i = 2, 5 do
            if side > 0 then w:triangle(p[1], p[i+1], p[i], colour) else w:triangle(p[1], p[i], p[i+1], colour) end
        end
    end
    if g.smooth then g:smooth(38) end
end

return Brake
