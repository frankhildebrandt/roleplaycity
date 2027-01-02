local Ends = require("games.linden.vehicles.coachwork.ends")
local Half = require("games.linden.vehicles.transit.bus.half")
local Livery = require("games.linden.vehicles.transit.bus.livery")
local Roof = require("games.linden.vehicles.transit.bus.roof")
local Window = require("games.linden.vehicles.transit.bus.window")
local glass, dark, white, red = 0x1538596b, 0x1d3039, 0xe9efe3, 0xc3362a
-- Dark wells between both wheels of an axle.
local function well(body, axle, r)
    local hull, inner, rows = body.hull, body.shape.arch.inner, {}
    body.g:box(0,0.65,axle, 2*inner,0.72,2*r,dark)
    for i = -2, 2 do
        local a = math.pi*i/4
        local p = hull:at("wall", axle + r*math.sin(a), hull.hub + r*math.cos(a), 0)
        rows[i+3] = {p, {inner, p[2], p[3]}}
    end
    body:grid(rows, dark, true)
end

local function mirrors(body)
    local g = body.g
    for sign = -1, 1, 2 do
        g:box(sign*1.262,1.98,-4.1, 0.176,0.4,0.1,dark)
        g:box(sign*1.13,2.47,-4.08, 0.3,0.05,0.05,dark)
    end
end

-- The bus from far away: closed walls with openings for the wheels, dark panes and the housing on the roof.
return function(body)
    local s, hull, rows = body.shape, body.hull, {}
    local r = s.arch.radius
    local function column(u, foot)
        rows[#rows+1] = {{u, foot or s.low}, {u, s.band[1]}, {u, s.band[2]}}
    end
    for _, x in ipairs({0, hull.flat, hull.flat + 0.5*hull.bend}) do column(hull:across(-1, x)) end
    column(hull.fore)
    for sign = -1, 1, 2 do
        for i = -2, 2 do
            local a = math.pi*i/4
            column(sign*hull.axle + r*math.sin(a), math.abs(i) < 2 and hull.hub + r*math.cos(a) or nil)
            if math.abs(i) == 2 then
                local u = sign*hull.axle + r*math.sin(a)
                table.insert(rows, i < 0 and #rows + 1 or #rows, {{u, hull.hub}, {u, s.band[1]}, {u, s.band[2]}})
            end
        end
    end
    column(s.left[#s.left][2])
    column(hull.aft)
    for _, x in ipairs({hull.flat + 0.5*hull.bend, hull.flat, 0}) do column(hull:across(1, x)) end
    local blind = #rows - 4
    body:skin("wall", rows, function(i, k)
        if k == 1 then return i < 4 and body.accent or body.paint end
        return (i == 3 or i == blind) and dark or glass
    end)
    Roof.far(body)
    mirrors(body)
    for sign = -1, 1, 2 do well(body, sign*hull.axle, r) end
    for _, pane in ipairs(s.left) do Window.grid(body, {pane[2] - 0.05, s.band[1], pane[2] + 0.05, s.band[2]}, 1, 1, -0.01, dark) end
    Ends.patch(body, -1, Ends.box(0, s.low, hull.flat, 0.5), -0.012, body.paint)
    Ends.patch(body, -1, s.headlamp.corners, -0.03, dark)
    Ends.patch(body, -1, Ends.box(0.6, 0.73, 0.88, 0.81), -0.034, white)
    Ends.patch(body, 1, Ends.corners(s.taillamp.frame), -0.03, dark)
    Ends.patch(body, 1, Ends.corners(s.taillamp.red), -0.034, red)
    Ends.patch(body, 1, Ends.box(0, 0.69, 0.66, 0.95), -0.012, dark)
    Livery.far(Half.new(body, -1), s.panels.left, s.lines.left)
    Livery.far(Half.new(body, 1), s.panels.right, s.lines.right)
    for _, p in ipairs(s.portals) do
        local a, b = hull:at("wall", p[1], s.low, -0.008), hull:at("wall", p[2], s.low, -0.008)
        body:quad(a, {a[1],s.band[1],a[3]}, {b[1],s.band[1],b[3]}, b, dark, true)
    end
end
