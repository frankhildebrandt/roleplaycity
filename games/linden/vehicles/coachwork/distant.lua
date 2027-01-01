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
    local nose = hull:across(-1,hull.flat)
    local _, front = hull:rim(hull:across(-1,0))
    local _, corner = hull:rim(nose)
    local _, side = hull:rim(hull.fore)
    body:quad(front, hull:foot(0), hull:foot(1), corner, body.paint, false)
    body:triangle(corner, hull:foot(1), side, body.paint)
    body:triangle(side, hull:foot(1), hull:foot(2), body.paint)
    body.g:box(0, s.low + 0.185, 0, 2*s.width - 0.276, 0.36, -2*s.front - 0.3, dark)
    local h, t, b = s.headlamp, s.taillamp.red, s.bumper
    local cover = b.face and b.face[1][3] == "paint" and body.paint or 0x1d2427
    for side = -1, 1, 2 do
        body.g:box(side*h.x, h.y, s.front+0.012, 1.7*(h.width or h.radius), 1.7*h.radius, 0.02, 0xdde8e7)
        body.g:box(side*(t[1]+t[3])/2, (t[2]+t[4])/2, s.rear-0.012, t[3]-t[1], t[4]-t[2], 0.02, 0xa81f19)
    end
    for sign = -1, 1, 2 do
        body.g:box(0, (b.low+b.high)/2, sign*(s.rear+0.03), 2*s.width-0.1, b.high-b.low, 0.14, cover)
    end
end
