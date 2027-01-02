local Body = require("games.linden.vehicles.coachwork.body")
local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Sheet = require("games.linden.vehicles.coachwork.sheet")
local patch = require("games.linden.vehicles.coachwork.patch")
local beam, core = 0x18fff0cd, 0x01fffdf0
-- Light on the lamps of a body, just in front of their glass. "side" is -1 for the left and 1 for the right.
local Glow = {}

-- A mesh that takes everything on the other side of the car.
local function reflected(g)
    return {triangle = function(_, ax,ay,az, bx,by,bz, cx,cy,cz, color)
        g:triangle(-ax,ay,az, -cx,cy,cz, -bx,by,bz, color)
    end}
end

-- A band across the whole tail needs more pieces than a lamp to follow the metal.
local function field(g, sign, side, corners, color, place)
    local sheet, c = Sheet.new(side > 0 and g or reflected(g)), Ends.corners(corners)
    local width = c[2][1] - c[1][1]
    sheet:grid(patch(c, width > 0.6 and math.ceil(width/0.1) or 4, 1, place), color, sign > 0, true)
end

-- "height" says how far the light stands in front of the metal, "surface" names another one than the wall.
function Glow.lens(g, spec, sign, side, corners, color, height, surface)
    local hull = Body.hull(spec)
    field(g, sign, side, corners, color, function(x, y)
        return hull:at(surface or "wall", hull:across(sign, x), y, -(height or sign < 0 and 0.003 or 0.009))
    end)
end
local lens = Glow.lens

-- A round or square lamp shines as a whole, a wide one with its bowls and the line below them.
function Glow.head(g, spec, side)
    local lamp, hull = spec.coach.headlamp, Body.hull(spec)
    local surface = lamp.wing and "wing" or "wall"
    local sunk = spec.coach.mask and spec.coach.mask.depth or 0
    for _, unit in ipairs(lamp.units or {{lamp.x, lamp.y, lamp.radius}}) do
        local p, r = hull:at(surface, hull:across(-1, unit[1]), unit[2], lamp.units and -0.002 or sunk-0.015), unit[3]
        local x, y, z = side*p[1], p[2], p[3]
        if lamp.width then
            g:box(x,y,z, 1.7*lamp.width,1.55*r,0.004,beam)
            g:box(x,y,z-0.003, 1.1*lamp.width,0.5*r,0.004,core)
        else
            g:tube(x,y,z, x,y,z-0.004, 0.84*r,0.8*r,18,beam)
            g:tube(x,y,z-0.004, x,y,z-0.006, 0.42*r,0.3*r,14,core)
        end
    end
    if lamp.line then lens(g, spec, -1, side, lamp.line, core, nil, surface) end
end

-- "white" is the colour of the reversing lamp, nothing leaves it dark.
function Glow.tail(g, spec, side, red, white)
    local lamp = spec.coach.taillamp
    lens(g, spec, 1, side, lamp.red, red)
    if lamp.lid then lens(g, spec, 1, side, lamp.lid, red) end
    if white then lens(g, spec, 1, side, lamp.white, white) end
end

-- The indicators lie in the lamps, or in front in the bumper.
function Glow.indicator(g, spec, sign, side, amber)
    local s, hull = spec.coach, Body.hull(spec)
    local lamp = sign < 0 and s.headlamp or s.taillamp
    if lamp.amber then return lens(g, spec, sign, side, lamp.amber, amber, nil, lamp.wing and "wing") end
    field(g, sign, side, s.bumper.indicator, amber, function(x, y)
        return Bumper.at(hull, hull:across(sign, x), y, -0.013)
    end)
end

return Glow
