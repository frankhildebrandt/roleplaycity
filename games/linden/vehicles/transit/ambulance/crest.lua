-- What carries the blue lights of the ambulance: the hood above the cab and the beam over the rear doors.
local Ends = require("games.linden.vehicles.coachwork.ends")
local Outline = require("games.linden.vehicles.coachwork.outline")
local Roof = require("games.linden.vehicles.transit.roof")
local Crest = {}
local black, dark, blue = 0x1a2023, 0x243138, 0x3d2450b4
local spread = Ends.spread

-- The corners of a lamp, moved outwards into its rubber frame.
local function frame(corners, margin)
    return Outline.round(corners, -margin, 0, 1, {12,1,12,1})
end

-- A blue lamp around a front corner, in a dark frame.
local function lamp(body)
    local corners = body.shape.beacon
    if not body.near then
        local rows = {}
        for i = 0, 3 do
            local function at(from, to)
                return {body.hull:across(-1, from[1] + (to[1]-from[1])*i/3), from[2], sink = -0.02}
            end
            rows[i+1] = {at(corners[1], corners[2]), at(corners[4], corners[3])}
        end
        return body:skin("wall", rows, blue)
    end
    Ends.lens(body, -1, corners, 0.012, blue, 0.002)
    Ends.ring(body, -1, {body.sink(frame(corners, 0.014), 0.001), body.sink(frame(corners, 0.008), -0.014), body.sink(frame(corners, 0), -0.0125)}, dark)
end

-- The hood above the cab, closed from below, with a lamp at each corner.
function Crest.hood(canopy)
    local s, hull = canopy.shape, canopy.hull
    local _, _, side = hull:corner(-1)
    Ends.plate(canopy, -1, spread(0, side, canopy:steps(16, 4)), {2.56, 2.59, 2.64, 2.68, 2.9})
    local rows = {}
    for i, v in ipairs({0, 1, 1.25, 1.5, 1.75, 2, 2.18}) do rows[i] = {hull:around(v, s.low, 0), hull:around(v, s.low, 0.27)} end
    canopy:grid(rows, black, true)
    lamp(canopy)
    Roof.build(canopy)
end

-- Three lamps between both blue ones on the beam show red and amber to the traffic behind.
function Crest.beam(body)
    local s, hull = body.shape, body.hull
    local _, _, side = hull:corner(1)
    Ends.plate(body, 1, spread(0, side, body:steps(8, 2)), {s.low, 3.05})
    local z, last = hull:shoulder(-1, 3), hull:shoulder(1, 3)
    body:skin("wall", {{{z, s.low}, {z, 3.05}}, {{last, s.low}, {last, 3.05}}}, body.paint)
    local _, _, front = hull:corner(-1)
    Ends.plate(body, -1, {0, 1, front}, {s.low, 3.05})
    Roof.build(body)
    Ends.lens(body, 1, s.beacon, 0.008, blue, 0.002)
    Ends.lens(body, 1, Ends.box(0, 2.925, 0.3, 3.02), 0.004, 0xa81f19, 0.002)
    Ends.lens(body, 1, Ends.box(0.36, 2.925, 0.62, 3.02), 0.004, 0xe58420, 0.002)
end

return Crest
