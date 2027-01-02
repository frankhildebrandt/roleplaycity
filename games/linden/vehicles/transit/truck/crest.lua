-- What stands on the cab of the truck: the deflector and the marker lamps above the windscreen.
local Body = require("games.linden.vehicles.coachwork.body")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Roof = require("games.linden.vehicles.transit.roof")
local Shape = require("games.linden.vehicles.transit.truck.shape")
local Panels = require("games.linden.vehicles.transit.panels")
local black, amber = 0x1a2023, 0xe58420

local function deflector(body)
    local s, hull = body.shape, body.hull
    local _, _, side = hull:corner(-1)
    local lines = Ends.spread(s.low, s.roof.top, body:steps(7, 2))
    Ends.plate(body, -1, Ends.spread(0, side, body:steps(14, 4)), lines)
    local rows = {{}, {}}
    for i, y in ipairs(lines) do rows[1][i], rows[2][i] = {hull:shoulder(-1, y), y}, {hull:shoulder(1, y), y} end
    body:skin("wall", rows, body.paint)
    Panels.bend(body, 1, {s.low, s.roof.top}, black, 0)
    Roof.build(body)
end

-- Five small lamps follow the bend of the roof.
local function markers(body)
    local hull, y = body.hull, body.shape.roof.top + 0.055
    for i = -2, 2 do
        local x = i*0.37
        local z = hull:wall(hull:across(-1, math.abs(x)), y)[3]
        body.g:box(x, y, z, 0.1, 0.034, 0.03, black, 0, 0.45)
        body.g:box(x, y+0.004, z-0.01, 0.082, 0.024, 0.03, amber, 0, 0.45)
    end
end

return function(g, level, paint, accent)
    deflector(Body.new(g, Shape.deflector, level, paint, accent))
    if level == 0 then markers(Body.new(g, Shape.cab, level, paint, accent)) end
end
