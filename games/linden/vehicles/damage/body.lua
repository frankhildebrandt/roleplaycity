local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Marks = require("games.linden.vehicles.damage.marks")
local Zones = require("games.linden.vehicles.damage.zones")
local bonnet = require("games.linden.vehicles.damage.bonnet")
local quad = require("games.linden.vehicles.surfaces").quad
local mid = require("games.linden.vehicles.custom.colour").mid

-- Raise a buckled lip around the point of impact, with a shaded recess and a rubbed lower edge.
local function dent(g, point, w, h, depth, paint)
    local shade = mid(paint, 0x18272b)
    local highlight = mid(paint, mid(paint, 0xd8dcd4))
    local center = point(-w*0.09, -h*0.1, 0.008)
    local edge, lip
    local function crease(u, v, lift, color)
        local a = point(w*u, h*v, -0.024)
        local b = point(w*u*0.65, h*v*0.55, depth*lift)
        if edge then
            quad(g, edge, a, b, lip, paint)
            g:triangle(lip[1],lip[2],lip[3], b[1],b[2],b[3], center[1],center[2],center[3], color)
        end
        edge, lip = a, b
    end
    crease(-1, -0.12, 0.26)
    crease(-0.49, -0.81, 0.8, paint)
    crease(-0.19, -0.68, 0.42, highlight)
    crease(0.39, -0.95, 1, paint)
    crease(0.68, -0.46, 0.35, highlight)
    crease(1, 0.25, 0.28, paint)
    crease(0.41, 0.53, 0.82, shade)
    crease(0.15, 1, 0.43, mid(paint,shade))
    crease(-0.42, 0.72, 0.75, shade)
    crease(-1, -0.12, 0.26, mid(paint,shade))
end

-- Use the door artwork mounts so the crease stays between the wheel arches and below the glass.
local function flank(g, s, sign, stage, paint, detail)
    local function point(x, y, d)
        return {sign*(s.stripeX+d), s.stripeY+y, s.stripeZ-sign*x}
    end
    local width = math.min(s.stripeLength/2, 1.45)
    if stage > 1 then
        local scale = stage == 3 and 1 or 0.65
        dent(g, point, width*scale, 0.233*scale, 0.072*scale, paint)
    end
    if detail then Marks.scuff(g, point, width*(0.39+0.17*stage), 0.046*stage, 0.01+stage*0.004) end
end

-- A loose section of bumper hangs on one end, with the reinforcement visible under the torn skin.
local function bumper(g, point, width, paint)
    local last
    local function section(x, y, d, h)
        local u = x*width
        local row = {
            point(u, y-h, d-0.045), point(u, y-h, d), point(u, y-0.38*h, d+0.008),
            point(u, y-0.21*h, d+0.011), point(u, y, d), point(u, y+0.016, d-0.061),
        }
        if last then
            for i, color in ipairs({0x151f25, 0x253035, 0x9ca6a6, paint, 0x19262c}) do
                quad(g, last[i], row[i], row[i+1], last[i+1], color)
            end
        end
        last = row
    end
    section(-0.74, 0.045, -0.024, 0.132)
    section(-0.43, 0.012, 0.054, 0.118)
    section(-0.26, -0.052, 0.094, 0.106)
    section(0.23, -0.117, 0.112, 0.087)
    section(0.54, -0.121, 0.163, 0.092)
    section(0.79, -0.17, 0.176, 0.066)
end

-- The height of the bumper and the colour of its skin. A car without one tears its low nose or its tail instead.
local function skin(s, front, paint)
    local c = s.coach
    if not c then return s.plateY, paint end
    if front and c.snout then return (c.low + c.nosepiece.low)/2, paint end
    if not front and c.stern then return (c.stern.low + c.stern.bar)/2, paint end
    return (c.bumper.low + c.bumper.high)/2, Bumper.color(c, paint)
end

local function endPanel(g, s, sign, stage, paint, detail)
    local front = sign < 0
    local z = front and s.frontZ or s.rearZ
    local height, color = skin(s, front, paint)
    local function point(x, y, d)
        return {sign*x, height+y, z+sign*d}
    end
    local w = s.stripeX
    if stage == 3 then bumper(g, point, w, color) end
    if detail then
        local function corner(x, y, d)
            return point(x+w*0.51, y, d)
        end
        Marks.scuff(g, corner, w*(0.18+0.055*stage), 0.042+0.011*stage, 0.015)
    end
    if stage == 1 then return end
    local x = front and s.lightX or s.tailX
    local y = front and s.lightY or s.tailY
    local lens = front and s.lightZ or s.tailZ
    for side = 1, stage == 3 and -1 or 1, -2 do
        local function lamp(u, v, d)
            return {sign*side*(x+u), y+side*v, lens+sign*d}
        end
        local h = s.coach and front and s.coach.headlamp.radius or 0.061
        Marks.lamp(g, lamp, 0.12, h, not front, detail)
    end
    if front and s.height < 2.5 then
        bonnet(g, s, stage, paint)
    elseif stage == 3 then
        local function panel(u, v, d)
            return {sign*u, y+v, lens+sign*d}
        end
        Marks.fold(g, panel, w*0.75, 0.149, 0.099, paint)
    end
end

return function(g, spec, zone, stage, paint, detail)
    if zone == Zones.left or zone == Zones.right then
        flank(g, spec, zone == Zones.left and -1 or 1, stage, paint, detail)
    else
        endPanel(g, spec, zone == Zones.front and -1 or 1, stage, paint, detail)
    end
end
