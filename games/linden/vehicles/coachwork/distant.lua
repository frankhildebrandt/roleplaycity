local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Ends = require("games.linden.vehicles.coachwork.ends")
local glass, dark = 0x1550707c, 0x12181b

local function house(body)
    local hull, cabin = body.hull, {}
    for i, v in ipairs({0, 1, 2, 3, 4, 5}) do cabin[i] = {hull:foot(v), (hull:head(v)), hull:lid(v)} end
    body:grid(cabin, function(i, k) return k == 2 and body.top or (i == 2 or i == 4) and body.paint or glass end)
    body:quad(hull:lid(1), {0, hull:lid(0)[2], hull:lid(0)[3]}, {0, hull:lid(5)[2], hull:lid(5)[3]}, hull:lid(4), body.top)
end

-- The windscreen, and the backrests in a dark opening.
local function open(body)
    local s, hull, spec = body.shape, body.hull, body.spec
    local screen, y = {}, s.belt - 0.06
    for i, v in ipairs({0, 1, 2}) do screen[i] = {hull:foot(v), (hull:head(v))} end
    body:grid(screen, function(i) return i == 1 and glass or s.screen or body.paint end)
    local front, side, rear = hull:foot(1), hull:foot(3), hull:foot(4)
    body:grid({{{0,y,front[3]}, {0,y,rear[3]}}, {{front[1],y,front[3]}, {rear[1],y,rear[3]}}, {{side[1],y,front[3]}, {side[1],y,side[3]}}}, dark)
    local z, from, to = spec.seatZ + 0.2, -spec.seatX - 0.24, -spec.seatX + 0.24
    for _, back in ipairs({false, true}) do
        body:grid({{{from,y,z}, {from,y+0.34,z}}, {{to,y,z}, {to,y+0.34,z}}}, s.seats.leather, back)
    end
end

-- A bar at each end, which stays inside the rounded corners.
local function bumpers(body)
    local s, hull = body.shape, body.hull
    local b = s.bumper
    local y, wide = (b.low+b.high)/2, 2*(hull.flat + s.corner*math.sqrt(1 - (1 - 0.05/s.corner)^2)) - 0.06
    for sign = -1, 1, 2 do
        local face = Bumper.at(hull, hull:across(sign, 0), y, 0)[3]
        body.g:box(0, y, face - sign*0.07, wide, b.high-b.low, 0.14, b.painted and body.paint or 0x1d2427)
    end
end

-- The outline of the car for the far distance: the same hull with few corners and tinted windows.
return function(body)
    local s, hull = body.shape, body.hull
    local plan = {{hull:across(-1,0)}, {hull:across(-1,hull.flat)}, {hull.fore}}
    for sign = -1, 1, 2 do
        local z, r = sign*hull.axle, s.arch.radius
        for _, p in ipairs({{-r,0}, {-0.7*r,0.95}, {0.7*r,0.95}, {r,0}}) do
            plan[#plan+1] = {z + p[1], p[2] > 0 and hull.hub + 0.75*r or nil}
        end
    end
    plan[#plan+1] = {hull.aft}
    plan[#plan+1] = {hull:across(1,hull.flat)}
    plan[#plan+1] = {hull:across(1,0)}
    local rows = {}
    for i, p in ipairs(plan) do
        local low, high = hull:rim(p[1])
        rows[i] = {hull:wall(p[1], p[2] or s.low), low, high}
    end
    body:grid(rows, body.paint)
    if s.soft then open(body) else house(body) end
    for sign = -1, s.boot and 1 or -1, 2 do
        local v = sign < 0 and 0 or 5
        local _, middle = hull:rim(hull:across(sign, 0))
        local _, corner = hull:rim(hull:across(sign, hull.flat))
        local _, side = hull:rim(sign < 0 and hull.fore or hull.aft)
        local foot, post, door = hull:foot(v), hull:foot(v - sign), hull:foot(v - 2*sign)
        body:grid({{middle, foot}, {corner, post}, {side, door}}, body.paint, sign > 0)
    end
    body.g:box(0, s.low + 0.185, 0, 2*s.width - 0.276, 0.36, -2*s.front - math.max(0.3, 2*s.corner), dark)
    local lamp = s.headlamp
    local r = lamp.radius and 0.85*lamp.radius
    local w = lamp.width and 0.85*lamp.width or r
    Ends.patch(body, -1, r and Ends.box(lamp.x-w, lamp.y-r, lamp.x+w, lamp.y+r) or lamp.corners, -0.004, 0xdde8e7)
    Ends.patch(body, 1, Ends.corners(s.taillamp.red), -0.004, 0xa81f19)
    bumpers(body)
end
