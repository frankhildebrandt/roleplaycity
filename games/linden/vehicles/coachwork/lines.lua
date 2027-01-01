local Joint = require("games.linden.vehicles.coachwork.joint")
local half, lift, bottom = 0.008, -0.004, 0.006

-- The simple body has no hollow joints. A dark line on the metal shows the edges of the doors instead.
return function(body)
    local s = body.shape
    local fold = body.hull.crease(0)
    local function line(z)
        local rows = {}
        for i, y in ipairs({s.sill, fold, s.belt - bottom}) do
            local middle = z[1] + (z[2]-z[1]) * (y-s.sill)/(s.belt-s.sill)
            rows[i] = {body.hull:at("wall", middle-half, math.min(y, body.hull.top(middle)), lift),
                       body.hull:at("wall", middle+half, math.min(y, body.hull.top(middle)), lift)}
        end
        body:grid(rows, Joint.color, true)
    end
    line(s.doors[1].front)
    for _, door in ipairs(s.doors) do line(door.rear) end
end
