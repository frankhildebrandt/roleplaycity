-- The car under its closed soft top. It is the same hull, but the rear pillar stands farther back than the edge of the
-- open cabin, and "soft" names the windows of the top.
local Soft, specs = {}, setmetatable({}, {__mode = "k"})

-- "pane" has the front and the rear edge of the side windows, each at the belt and at the lintel. The top of the rear
-- edge goes on to the edge of the roof.
local function shape(coach)
    local soft = coach.soft
    local p, belt, lintel = soft.pane, coach.belt, coach.lintel
    local eaves = p[4] + (p[4]-p[3]) * 0.04/(lintel-belt)
    return setmetatable({
        boot = setmetatable({heel = soft.heel, window = soft.window}, {__index = coach.boot}),
        doors = {{pane = p}}, quarter = {p[3], p[4], eaves, p[3]},
        hatch = soft.hatch, shelf = coach.boot.window, rearlight = soft.rearlight,
    }, {__index = coach})
end

function Soft.spec(spec)
    specs[spec] = specs[spec] or setmetatable({coach = shape(spec.coach)}, {__index = spec})
    return specs[spec]
end

return Soft
