local Ends = require("games.linden.vehicles.coachwork.ends")
local glass, dark = 0x1550707c, 0x12181b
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
    local cabin = {}
    for i, v in ipairs({0, 1, 2, 3, 4, 5}) do cabin[i] = {hull:foot(v), (hull:head(v)), hull:lid(v)} end
    body:grid(cabin, function(i, k) return k == 2 and body.top or (i == 2 or i == 4) and body.paint or glass end)
    body:quad(hull:lid(1), {0, hull:lid(0)[2], hull:lid(0)[3]}, {0, hull:lid(5)[2], hull:lid(5)[3]}, hull:lid(4), body.top)
    for sign = -1, s.boot and 1 or -1, 2 do
        local v = sign < 0 and 0 or 5
        local _, middle = hull:rim(hull:across(sign, 0))
        local _, corner = hull:rim(hull:across(sign, hull.flat))
        local _, side = hull:rim(sign < 0 and hull.fore or hull.aft)
        local foot, post, door = hull:foot(v), hull:foot(v - sign), hull:foot(v - 2*sign)
        body:grid({{middle, foot}, {corner, post}, {side, door}}, body.paint, sign > 0)
    end
    body.g:box(0, s.low + 0.185, 0, 2*s.width - 0.276, 0.36, -2*s.front - 0.3, dark)
    local lamp = s.headlamp
    local r = lamp.radius and 0.85*lamp.radius
    local w = lamp.width and 0.85*lamp.width or r
    Ends.patch(body, -1, r and Ends.box(lamp.x-w, lamp.y-r, lamp.x+w, lamp.y+r) or lamp.corners, -0.004, 0xdde8e7)
    Ends.patch(body, 1, Ends.corners(s.taillamp.red), -0.004, 0xa81f19)
    local bumper = s.bumper
    for sign = -1, 1, 2 do
        body.g:box(0, (bumper.low+bumper.high)/2, sign*(s.rear+bumper.out-0.085), 2*s.width-0.1, bumper.high-bumper.low, 0.14, bumper.painted and body.paint or 0x1d2427)
    end
end
