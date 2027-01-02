local Outline = require("games.linden.vehicles.coachwork.outline")
-- Upholstered cushions with rounded edges: a shell of leather around a raised panel of cloth.
local Seats = {}

-- Coloured stitching along both edges of the panel in the middle of a cushion.
local function stitches(body, rows, up, color, only)
    for i = 1, #rows-1 do
        local p = (rows[i][1].inside and rows[i] or rows[i+1])
        if rows[i][1].inside ~= rows[i+1][1].inside then
            local strip = {}
            for k = 1, #p do
                local x, y, z = p[k][1], p[k][2] + 0.003*up[1], p[k][3] + 0.003*up[2]
                strip[k] = {{x-0.004,y,z}, {x+0.004,y,z}}
            end
            body:grid(strip, color, true, only)
        end
    end
end

-- A cushion between two ends. Each end names its middle, its half width and half thickness; the thickness points along
-- "up" {y, z}. The last colour covers the panel in the middle of the upper side. "only" keeps it from being mirrored.
local function cushion(body, from, to, up, leather, cloth, only)
    local rows, pieces = {}, body:steps(3, 1)
    local stations = body.near and {{0,0.66}, {0.07,1}, {0.93,1}, {1,0.66}} or {{0,1}, {1,1}}
    local caps = {{}, {}}
    for k, station in ipairs(stations) do
        local t, size = station[1], station[2]
        local function at(i) return from[i] + (to[i]-from[i])*t end
        local w, h = at(4) - (1-size)*at(5)*1.2, at(5)*size
        local loop = Outline.round({{-w,-h}, {w,-h}, {w,h}, {-w,h}}, 0, body:steps(0.72*h, 0), body:steps(2, 1), {1, 1, pieces, 1})
        for i, p in ipairs(loop) do
            rows[i] = rows[i] or {}
            local inside = math.abs(p[1]) < 0.7*w and p[2] > 0
            local lift = p[2] - (inside and body.near and k > 1 and k < #stations and 0.012 or 0)
            rows[i][k] = {at(1) + p[1], at(2) + up[1]*lift, at(3) + up[2]*lift, inside = inside}
            if k == 1 then caps[1][i] = rows[i][k] elseif k == #stations then caps[2][i] = rows[i][k] end
        end
    end
    local function color(i, k)
        return rows[i][k].inside and rows[i+1][k].inside and k > 1 and k < #stations-1 and cloth or leather
    end
    body:grid(rows, color, false, only)
    local seats = body.shape.seats
    if body.near and seats and seats.seam then stitches(body, rows, up, seats.seam, only) end
    body:fill(caps[2], leather, false, only)
    body:fill(caps[1], leather, true, only)
end

Seats.cushion = cushion

-- A headrest on two pins above a backrest. One in the middle of the car stands alone.
local function headrest(body, x, y, z, leather, cloth)
    cushion(body, {x,y+1.31,z+0.23, 0.15,0.045}, {x,y+1.14,z+0.214, 0.17,0.058}, {0.08,-1}, leather, cloth, x == 0)
    if not body.near then return end
    for side = -1, x == 0 and -1 or 1, 2 do
        for pin = -1, 1, 2 do
            body.g:tube(side*x+pin*0.06,y+1.06,z+0.212, side*x+pin*0.06,y+1.17,z+0.216, 0.007,0.007,6,0xb4bbb5)
        end
    end
end

-- Each pair of seats stands behind its floor points, see seating.lua. Cushions run from the back to the front and
-- backrests downwards. "sport" seats are made in one piece. The model names half the width of the bench and its floor
-- point, whose cushion ends behind the seats before it. "pair" puts two more single seats in the middle of the car,
-- "rests" lists the headrests of the bench. What lies below the windows of a closed car is left out at a distance.
function Seats.build(body)
    local spec, s = body.spec, body.shape.seats
    local x, y, z = -spec.seatX, spec.seatY, spec.seatZ
    local leather, cloth = s.leather, s.cloth
    local seen = body.near or body.shape.soft
    for _, place in ipairs({z, s.pair}) do
        if seen then
            cushion(body, {x,y+0.372,place+0.17, 0.262,0.096}, {x,y+0.386,place-0.345, 0.262,0.088}, {1,0}, leather, cloth)
        end
        if s.sport then
            cushion(body, {x,y+1.3,place+0.235, 0.15,0.05}, {x,y+0.45,place+0.14, 0.268,0.08}, {0.11,-0.99}, leather, cloth)
        else
            cushion(body, {x,y+1.095,place+0.212, 0.228,0.06}, {x,y+0.45,place+0.14, 0.262,0.072}, {0.12,-0.99}, leather, cloth)
            headrest(body, x, y, place, leather, cloth)
        end
    end
    if not s.bench then return end
    local half = s.bench[1]
    local front = math.max(s.bench[3]-0.25, (s.pair or z)+0.245)
    x, y, z = half + 0.003, s.bench[2], s.bench[3]
    cushion(body, {x,y+1.09,z+0.255, half-0.01,0.055}, {x,y+0.47,z+0.17, half,0.07}, {0.14,-0.99}, leather, cloth)
    if s.headrests then
        cushion(body, {x,y+1.245,z+0.275, 0.13,0.038}, {x,y+1.12,z+0.262, 0.145,0.048}, {0.1,-0.99}, leather, cloth)
    end
    if not seen then return end
    cushion(body, {x,y+0.405,z+0.21, half,0.086}, {x,y+0.418,front, half,0.076}, {1,0}, leather, cloth)
    for _, place in ipairs(s.rests or {}) do headrest(body, place, y, z+0.04, leather, cloth) end
end

return Seats
