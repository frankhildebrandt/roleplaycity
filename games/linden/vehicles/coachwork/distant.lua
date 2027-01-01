local Bumper = require("games.linden.vehicles.coachwork.bumper")
local glass, dark, plastic = 0x1550707c, 0x12181b, 0x22292d

-- A flat patch on the nose (-1) or the tail (1).
local function patch(body, sign, x1, y1, x2, y2, color)
    local rows = {}
    for i, x in ipairs({x1, x2}) do
        local u = body.hull:across(sign, x)
        rows[i] = {body.hull:at("wall", u, y1, -0.006), body.hull:at("wall", u, y2, -0.006)}
    end
    body:grid(rows, color, sign > 0)
end

-- Both bumpers as plain strips around the corners. A painted one keeps the dark band along its upper edge.
local function bumpers(body)
    local b, hull, tone = body.shape.bumper, body.hull, Bumper.color(body.shape, body.paint)
    local band = tone == body.paint and b.low + 0.67*(b.high-b.low) or b.high
    for sign = -1, 1, 2 do
        local rows = {}
        for i, u in ipairs({hull:across(sign, 0), hull:across(sign, hull.flat), sign < 0 and b.front or b.rear}) do
            rows[i] = {Bumper.at(hull, u, b.low, 0), Bumper.at(hull, u, band, 0), Bumper.at(hull, u, b.high, 0),
                       Bumper.at(hull, u, b.high, i < 3 and b.out or b.side)}
        end
        body:grid(rows, function(_, k) return k == 1 and tone or plastic end, sign > 0)
    end
end

-- Wide cladding as a dark edge around the wheels.
local function arches(body)
    local s, hull = body.shape, body.hull
    if not s.cladding or s.cladding.square == 0 then return end
    local r, lip = s.arch.radius, s.arch.radius + s.cladding.lip + s.cladding.square/2
    for sign = -1, 1, 2 do
        local rows = {}
        for i, p in ipairs({{-1,0}, {-0.7,0.75}, {0.7,0.75}, {1,0}}) do
            local function at(reach)
                return hull:at("wall", sign*hull.axle + p[1]*reach, p[2] > 0 and hull.hub + p[2]*reach or s.low, -0.02)
            end
            rows[i] = {at(r), at(lip)}
        end
        body:grid(rows, plastic)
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
    local lamp, t = s.headlamp, s.taillamp.red
    local w, r = 0.85*(lamp.width or lamp.radius), 0.85*lamp.radius
    patch(body, -1, lamp.x-w, lamp.y-r, lamp.x+w, lamp.y+r, 0xdde8e7)
    patch(body, 1, t[1], t[2], t[3], t[4], 0xa81f19)
    bumpers(body)
    arches(body)
end
